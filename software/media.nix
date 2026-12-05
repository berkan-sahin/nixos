{pkgs, ...}:
{
    environment.systemPackages = with pkgs; [ jellyfin-desktop ani-cli mpv mpd ];
}
