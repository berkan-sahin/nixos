# VSCode, full emacs (doom) and its dependencies, tributary (git client)
{ config, lib, pkgs, ... }:

let
  # not in nixpkgs: wrap the upstream AppImage (https://github.com/shikoko/tributary).
  # version/url/hash live in tributary.json; run `update-tributary` to bump to the latest release.
  release = lib.importJSON ./tributary.json;

  tributary = pkgs.appimageTools.wrapType2 rec {
    pname = "tributary";
    inherit (release) version;
    src = pkgs.fetchurl { inherit (release) url hash; };
    # the FHS sandbox only links a fixed set of host /etc entries; expose the
    # system gitconfig so git inside sees the credential helper (GCM)
    extraBwrapArgs = [ "--symlink" "/.host-etc/gitconfig" "/etc/gitconfig" ];
    extraInstallCommands =
      let contents = pkgs.appimageTools.extract { inherit pname version src; };
      in ''
        install -Dm444 ${contents}/Tributary.desktop -t $out/share/applications
        cp -r ${contents}/usr/share/icons $out/share
      '';
  };

  # rewrites tributary.json in the config repo (cwd's git root, else ~/nixos) to the latest stable release
  update-tributary = pkgs.writeShellApplication {
    name = "update-tributary";
    runtimeInputs = with pkgs; [ curl jq git nix ];
    text = ''
      repo=$(git rev-parse --show-toplevel 2>/dev/null || echo "$HOME/nixos")
      file="$repo/software/tributary.json"
      [[ -f $file ]] || { echo "not found: $file" >&2; exit 1; }

      release=$(curl -fsSL https://api.github.com/repos/shikoko/tributary/releases/latest)
      version=$(jq -r '.tag_name | ltrimstr("v")' <<<"$release")
      url=$(jq -r '[.assets[] | select(.name | endswith("_amd64.AppImage"))][0].browser_download_url' <<<"$release")
      [[ $url != null ]] || { echo "no amd64 AppImage in release $version" >&2; exit 1; }

      current=$(jq -r .version "$file")
      if [[ $version == "$current" ]]; then
        echo "tributary is up to date ($current)"
        exit 0
      fi

      hash=$(nix store prefetch-file --json "$url" | jq -r .hash)
      jq -n --arg version "$version" --arg url "$url" --arg hash "$hash" \
        '{ $version, $url, $hash }' > "$file"
      echo "tributary: $current -> $version (rebuild to apply)"
    '';
  };
in
{
  environment.systemPackages = with pkgs; [ vscode emacs ]
    # GUI-only: install only on hosts with an X11/Wayland session
    ++ lib.optionals config.services.graphical-desktop.enable [ tributary update-tributary ];
}
