# VRGB: RGB control for the ASUS Vivobook ITE5570 HID LampArray keyboard (this laptop).
# Upstream is not a flake, so it is pulled in as a plain source input in flake.nix.
{ inputs, pkgs, ... }:

let
  src = inputs.vrgb;

  vrgb = pkgs.python3Packages.buildPythonApplication {
    pname = "vrgb";
    version = "1.1.0";
    inherit src;
    pyproject = true;
    build-system = [ pkgs.python3Packages.setuptools ];
    doCheck = false;
    meta.mainProgram = "vrgb";
  };

  vrgb-gui = pkgs.python3Packages.buildPythonApplication {
    pname = "vrgb-gui";
    version = "1.1.0";
    src = "${src}/suite";
    pyproject = true;
    build-system = [ pkgs.python3Packages.setuptools ];
    dependencies = [ vrgb pkgs.python3Packages.pyqt6 ];
    nativeBuildInputs = [ pkgs.qt6.wrapQtAppsHook ];
    buildInputs = [ pkgs.qt6.qtbase pkgs.qt6.qtwayland ];
    dontWrapQtApps = true;
    preFixup = ''
      makeWrapperArgs+=("''${qtWrapperArgs[@]}")
    '';
    postInstall = ''
      install -Dm644 ${src}/suite/data/vrgb-gui.desktop $out/share/applications/vrgb-gui.desktop
      for size in 16 24 32 48 64 128 256; do
        install -Dm644 ${src}/suite/data/icons/''${size}x''${size}/vrgb.png \
          $out/share/icons/hicolor/''${size}x''${size}/apps/vrgb.png
      done
    '';
    doCheck = false;
    meta.mainProgram = "vrgb-gui";
  };

  # non-root access to the keyboard's hidraw node
  udevRules = pkgs.runCommand "vrgb-udev-rules" { } ''
    install -Dm644 ${src}/packaging/70-vrgb.rules $out/lib/udev/rules.d/70-vrgb.rules
  '';
in
{
  environment.systemPackages = [ vrgb vrgb-gui ];
  services.udev.packages = [ udevRules ];

  users.groups.vrgb = { };
  users.users.bsahin.extraGroups = [ "vrgb" ];

  # required by the verified 0B05:19B6 mapping
  boot.kernelModules = [ "asus-nb-wmi" ];

  systemd.user.services.vrgb-restore = {
    description = "Restore VRGB keyboard lighting state";
    after = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    # exec, not oneshot: `vrgb restore` keeps running to drive the rainbow cycle
    serviceConfig = {
      Type = "exec";
      ExecStart = "${vrgb}/bin/vrgb restore";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };

  systemd.user.services.vrgb-gui = {
    description = "VRGB Suite tray (restores lighting at login, idle auto-off, daytime-off)";
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    requisite = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${vrgb-gui}/bin/vrgb-gui --tray";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
