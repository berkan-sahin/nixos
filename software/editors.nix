# VSCode, full emacs (doom) and its dependencies, tributary (git client)
{ config, lib, pkgs, ... }:

let
  # not in nixpkgs: wrap the upstream AppImage (https://github.com/shikoko/tributary)
  tributary = pkgs.appimageTools.wrapType2 rec {
    pname = "tributary";
    version = "0.26.0";
    src = pkgs.fetchurl {
      url = "https://github.com/shikoko/tributary/releases/download/v${version}/Tributary_${version}_amd64.AppImage";
      hash = "sha256-3xvb5bEHAtxSy5aXZ/65fbiOOFzkEVdCldBhSyX67U0=";
    };
    extraInstallCommands =
      let contents = pkgs.appimageTools.extract { inherit pname version src; };
      in ''
        install -Dm444 ${contents}/Tributary.desktop -t $out/share/applications
        cp -r ${contents}/usr/share/icons $out/share
      '';
  };
in
{
  environment.systemPackages = with pkgs; [ vscode emacs ]
    # GUI-only: install only on hosts with an X11/Wayland session
    ++ lib.optional config.services.graphical-desktop.enable tributary;
}
