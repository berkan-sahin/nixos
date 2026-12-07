# navi: ASUS Vivobook laptop (Intel Core Ultra 200V). Only hardware-tied settings live here.
{ ... }:

{
  networking.hostName = "navi";

  # RGB controller support (OpenRGB; the keyboard itself is handled in vrgb.nix)
  services.hardware.openrgb.enable = true;

  my.locale.formats = "en_CA.UTF-8";

  # Do not change; tied to the release this machine was first installed with.
  system.stateVersion = "26.11";
}
