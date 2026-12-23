{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };

  # Sunshine: game streaming host for Moonlight clients
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true; # needed for KMS capture under Wayland
    openFirewall = true;
    settings.sunshine_name = "navi";
  };

  environment.systemPackages = with pkgs; [ protonup-qt ns-usbloader ];
  services.udev.packages = with pkgs; [ ns-usbloader ];
  networking.firewall.allowedTCPPorts = [ 6018 ]; # ns-usbloader network install

  # OmniRCM: let the user talk to a Switch in RCM (Tegra APX) mode without root
  users.groups.nintendo_switch = { };
  users.users."bsahin".extraGroups = [ "nintendo_switch" ];
  services.udev.extraRules = ''
    SUBSYSTEMS=="usb", ATTRS{manufacturer}=="NVIDIA Corp.", ATTRS{product}=="APX", GROUP="nintendo_switch", MODE="0660"
  '';

  # Prebuilt binaries. nix-ld's base set (libstdc++, zlib, openssl, bzip2,
  # systemd/udev, ...) is always merged in, so only extras are listed here.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # OmniRCM (.NET + Avalonia/Skia, X11); built with invariant globalization so no ICU
      fontconfig
      libX11
      libICE
      libSM
      libXi
      libXcursor
      libXrandr
      libXext
      libGL
      libusb1 # dlopened for RCM

      # NSWTL Client (bundled PySide6/Qt6 incl. WebEngine + Multimedia)
      freetype
      glib
      dbus
      krb5
      brotli
      libxkbcommon
      libdrm
      libgbm
      wayland
      libpulseaudio
      alsa-lib
      nss
      nspr
      libxcb
      libxcb-wm # icccm
      libxcb-keysyms
      libXfixes
      libXdamage
      libXcomposite
      libXtst
      libxkbfile
    ];
  };
}
