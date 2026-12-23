# KDE Plasma desktop and KDE-specific software
{ pkgs, ... }:

{
  services.xserver.enable = true;
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  environment.systemPackages = with pkgs.kdePackages; [
    kdeconnect-kde
    kpat
    kblocks
    kshisen
    kio kio-fuse kio-extras

    # oxygen related packages
    oxygen oxygen-sounds
  ] ++ [pkgs.qbittorrent];
}
