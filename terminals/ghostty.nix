# ghostty; config from the dotfiles repo (shared with macOS)
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.ghostty ];

  home-manager.users.bsahin = { dotfiles, ... }: {
    xdg.configFile."ghostty/config.ghostty".source = "${dotfiles}/ghostty/.config/ghostty/config.ghostty";
  };
}
