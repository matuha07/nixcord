{
  services.koito = {
    enable = true;
    environment = {
      KOITO_SUBSONIC_URL = "http://localhost:4533";
      KOITO_BIND_ADDR = "127.0.0.1";
      KOITO_LOG_LEVEL= "debug";
    };
  };
}
