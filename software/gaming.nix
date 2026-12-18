{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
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

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # the one from your error
      fontconfig.lib
      freetype
      expat

      # .NET runtime basics
      stdenv.cc.cc.lib   # libstdc++
      zlib
      icu
      openssl

      # Avalonia on X11
      libX11
      libICE
      libSM
      libXi
      libXcursor
      libXrandr
      libXext
      libGL

      # OmniRCM loads libusb-1.0.so at runtime
      libusb1

      # NSWTL Client (bundled PySide6/Qt6)
      glib
      libxkbcommon
      dbus.lib
      libdrm
      libgbm
      libpulseaudio
      alsa-lib
      krb5
      brotli.lib
      udev
      nss
      nspr
      cups.lib
      gtk3
      pango
      cairo
      gdk-pixbuf
      atk
      harfbuzz
      bzip2
      wayland
      libxcb
      libxcb-util
      libxcb-wm
      libxcb-keysyms
      libxcb-render-util
      libxcb-image
      libxcb-cursor
      libXfixes
      libXdamage
      libXcomposite
      libXtst
      libxkbfile
    ];
  };
}
