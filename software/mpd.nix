# mpd as a user service with the config from the dotfiles repo (the config keeps its state in ~/.mpd)
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.mpd ];

  home-manager.users.bsahin = { dotfiles, ... }: {
    xdg.configFile."mpd/mpd.conf".source = "${dotfiles}/mpd/.config/mpd/mpd.conf";

    systemd.user.services.mpd = {
      Unit.Description = "Music Player Daemon";
      Service = {
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/.mpd";
        ExecStart = "${pkgs.mpd}/bin/mpd --no-daemon %h/.config/mpd/mpd.conf";
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}
