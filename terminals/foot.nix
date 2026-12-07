# foot, run as foot --server with footclient windows (configured through home-manager).
# Mirrors the kitty setup: Catppuccin Macchiato, IosevkaTermSlab Nerd Font Mono 12, 0.8 opacity + blur.
# Blur needs a compositor implementing ext-background-effect-v1 (KWin does).
{ pkgs, ... }:

{
  home-manager.users.bsahin.programs.foot = {
    enable = true;
    server.enable = true; # systemd user service started with the graphical session

    settings = {
      main = {
        font = "IosevkaTermSlab Nerd Font Mono:weight=medium:size=12";
      };

      # Catppuccin Macchiato (same values as kitty's current-theme.conf)
      colors-dark = {
        alpha = "0.8";
        blur = "yes";

        foreground = "CAD3F5";
        background = "24273A";
        selection-foreground = "24273A";
        selection-background = "F4DBD6";
        cursor = "24273A F4DBD6"; # <text> <cursor>
        urls = "F4DBD6";

        regular0 = "494D64";
        regular1 = "ED8796";
        regular2 = "A6DA95";
        regular3 = "EED49F";
        regular4 = "8AADF4";
        regular5 = "F5BDE6";
        regular6 = "8BD5CA";
        regular7 = "B8C0E0";

        bright0 = "5B6078";
        bright1 = "ED8796";
        bright2 = "A6DA95";
        bright3 = "EED49F";
        bright4 = "8AADF4";
        bright5 = "F5BDE6";
        bright6 = "8BD5CA";
        bright7 = "A5ADCB";
      };
    };
  };
}
