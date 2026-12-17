{
  services.forgejo = {
    enable = true;
    settings = {
      server = {
        DOMAIN = "git.bigboobs.dev";
        ROOT_URL = "https://git.bigboobs.dev";
        HTTP_PORT = 3001;
      };
      service.DISABLE_REGISTRATION = true;
    };
  };
}
