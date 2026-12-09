{ pkgs, ... }:
{
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "motya";
        email = "mmotyaa@proton.me";
      };
      ui = {
        editor = "nvim";
      };
    };
  };
}
