{ pkgs, lidarr ? pkgs.lidarr }:
assert toString lidarr == "/nix/store/j13ax3jna71n23kkgha0qll6kvmr52zf-lidarr-3.1.6.5079";
assert toString lidarr.src == "/nix/store/0pvkzj9y7a6acqxqixl4c0qpk9f4br32-source";
pkgs.runCommand "kanade-lidarr-api-${lidarr.version}" {
  nativeBuildInputs = [ pkgs.dotnetCorePackages.sdk_8_0 ];
} ''
  export HOME=$TMPDIR DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_PROCESSOR_COUNT=2
  cp -r ${lidarr.src}/src/Lidarr.Api.V1 api
  chmod -R u+w api
  cp ${./api.csproj} api/Lidarr.Api.V1.csproj
  cp ${./KanadeController.cs} api/
  echo '<configuration><packageSources><clear/></packageSources></configuration>' > NuGet.Config
  dotnet build api -c Release -p:Lib=${lidarr}/lib/lidarr/bin -o build
  mkdir $out
  cp build/Lidarr.Api.V1.{dll,pdb} $out/
''
