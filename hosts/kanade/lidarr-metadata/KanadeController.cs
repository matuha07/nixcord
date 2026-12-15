using System;
using System.Linq;
using System.Net;
using Lidarr.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using NzbDrone.Core.Music;
using NzbDrone.Core.MetadataSource;
using NzbDrone.Core.ImportLists.Exclusions;

namespace Lidarr.Api.V1.Albums
{
    [Authorize(AuthenticationSchemes = "API"), V1ApiController]
    public sealed class KanadeController : ControllerBase
    {
        private static readonly object Gate = new object();
        private bool Local => HttpContext.Connection.RemoteIpAddress is IPAddress addr &&
            IPAddress.IsLoopback(addr) && Request.Headers.ContainsKey("X-Api-Key");

        [HttpGet]
        public IActionResult Capability() => Local ? Ok(new { version = "metadata-only-1" }) : Forbid("API");

        public sealed class Expected
        {
            public string Artist { get; set; }
            public string Path { get; set; }
            public string Group { get; set; }
            public string Edition { get; set; }
            public string[] Tracks { get; set; }
        }

        [HttpPost]
        public IActionResult Register([FromBody] Expected q, [FromServices] IArtistService artists,
            [FromServices] IAlbumService albums, [FromServices] IReleaseService releases,
            [FromServices] ITrackService tracks, [FromServices] IArtistMetadataRepository credits,
            [FromServices] IProvideAlbumInfo provider, [FromServices] IImportListExclusionService exclusions)
        {
            if (!Local) return Forbid("API");
            const string root = "/home/motya/music-sorted/";
            if (q?.Path == null || !q.Path.StartsWith(root, StringComparison.Ordinal) ||
                q.Path.Length <= root.Length || q.Path.Substring(root.Length).Contains('/') ||
                q.Path.Substring(root.Length) is "." or ".." ||
                !Guid.TryParseExact(q.Group, "D", out _) || !Guid.TryParseExact(q.Edition, "D", out _) ||
                !Guid.TryParseExact(q.Artist, "D", out _) || q.Tracks == null ||
                q.Tracks.Length < 3 || q.Tracks.Length > 150) return BadRequest();

            lock (Gate)
            {
                var info = provider.GetAlbumInfo(q.Group);
                var source = info.Item2;
                if (info.Item1 != q.Artist || source.ForeignAlbumId != q.Group ||
                    source.AlbumReleases.Value.Count != 1) return Conflict();
                var edition = source.AlbumReleases.Value.Single();
                var list = edition.Tracks.Value.OrderBy(t => t.MediumNumber).ThenBy(t => t.AbsoluteTrackNumber).ToList();
                var artist = artists.FindById(q.Artist);
                if (artist == null || artist.Path != q.Path || artist.ForeignArtistId != q.Artist ||
                    exclusions.FindByForeignId(q.Group) != null || exclusions.FindByForeignId(q.Artist) != null ||
                    edition.ForeignReleaseId != q.Edition || edition.TrackCount != q.Tracks.Length ||
                    list.Any(t => t.TrackFileId != 0 || t.Duration <= 0 || string.IsNullOrEmpty(t.Title)) ||
                    !list.Select(t => t.ForeignTrackId + "/" + t.ForeignRecordingId).SequenceEqual(q.Tracks) ||
                    list.Select(t => t.ForeignTrackId).Distinct().Count() != list.Count ||
                    albums.FindById(q.Group) != null || source.OldForeignAlbumIds.Any(id => albums.FindById(id) != null) ||
                    releases.GetReleasesForRefresh(-1, edition.OldForeignReleaseIds.Append(q.Edition).ToList()).Any() ||
                    tracks.GetTracksForRefresh(-1, list.SelectMany(t => t.OldForeignTrackIds.Append(t.ForeignTrackId)).ToList()).Any())
                    return Conflict();

                // Only insert missing credits. Never merge releases or update old artists.
                var needed = list.Select(t => t.ArtistMetadata.Value).DistinctBy(x => x.ForeignArtistId).ToList();
                var ids = needed.Select(x => x.ForeignArtistId).ToList();
                var known = credits.FindById(ids).ToDictionary(x => x.ForeignArtistId);
                var missing = needed.Where(x => !known.ContainsKey(x.ForeignArtistId)).ToList();
                if (missing.Count > 0) credits.InsertMany(missing);
                known = credits.FindById(ids).ToDictionary(x => x.ForeignArtistId);
                if (known.Count != ids.Count) return Conflict();

                var album = new Album { Artist = artist, ArtistMetadataId = artist.ArtistMetadataId,
                    ArtistMetadata = artist.Metadata.Value, Added = DateTime.UtcNow, Monitored = false,
                    AnyReleaseOk = true, AddOptions = new AddAlbumOptions { AddType = AlbumAddType.Manual } };
                album.UseMetadataFrom(source);
                albums.AddAlbum(album, false);
                edition.AlbumId = album.Id;
                edition.Album = album;
                edition.Monitored = true;
                releases.InsertMany(new() { edition });
                foreach (var t in list)
                {
                    t.AlbumReleaseId = edition.Id;
                    t.AlbumRelease = edition;
                    t.ArtistMetadataId = known[t.ArtistMetadata.Value.ForeignArtistId].Id;
                }
                tracks.InsertMany(list);
                return Ok(new { albumId = album.Id });
            }
        }
    }
}
