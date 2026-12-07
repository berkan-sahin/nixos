# kitty; per-file live links so kitty can still write local files (dark-theme.auto.conf) in ~/.config/kitty
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.kitty ];

  home-manager.users.bsahin = { dotfilesLive, ... }: {
    xdg.configFile = {
      "kitty/kitty.conf".source = dotfilesLive "kitty/.config/kitty/kitty.conf";
      "kitty/current-theme.conf".source = dotfilesLive "kitty/.config/kitty/current-theme.conf";
      "kitty/Catppuccin-Macchiato.conf".source = dotfilesLive "kitty/.config/kitty/Catppuccin-Macchiato.conf";
    };
  };
}
