{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.zathura ];

  home-manager.users.bsahin = { dotfiles, ... }: {
    xdg.configFile."zathura/zathurarc".source = "${dotfiles}/zathura/.config/zathura/zathurarc";
  };
}
