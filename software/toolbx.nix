# Toolbx (containers/toolbox), built from upstream: the nixpkgs package is
# unmaintained and far behind. Upstream is not a flake, so it is pulled in as a
# plain source input in flake.nix.
#
# After bumping the `toolbx` input, rebuild and replace vendorHash with the
# hash Nix reports.
{ inputs, pkgs, lib, ... }:

let
  src = inputs.toolbx;
  version = builtins.head (builtins.match
    "[^#]*project\\([^)]*[[:space:]]version: '([^']+)'.*"
    (builtins.readFile "${src}/meson.build"));

  toolbx = pkgs.buildGoModule {
    pname = "toolbx";
    inherit version src;
    modRoot = "src";
    vendorHash = "sha256-VaHqSUJenRMJYDsRTH2FDW8Hi4Fsgnp0IyfCHwhGDwc=";

    nativeBuildInputs = with pkgs; [ go-md2man installShellFiles ];
    buildInputs = [ pkgs.shadow ]; # libsubid

    # Upstream points the ELF interpreter and rpath at /run/host/usr/lib64 so
    # the host binary also runs inside the container, where it is the entry
    # point. Our binary, and libsubid's closure, live in /nix/store, which the
    # container doesn't have, so bind-mount the store read-only instead. That
    # exposes nothing new: all of the host's / is already at /run/host.
    postPatch = ''
      substituteInPlace src/cmd/create.go --replace-fail \
        '"--volume", runtimeDirectoryMountArg,' \
        '"--volume", runtimeDirectoryMountArg, "--volume", "/nix/store:/nix/store:ro",'

      # dlopen()ed by soname, which nothing on NixOS would resolve
      substituteInPlace src/pkg/utils/libsubid-wrappers.c --replace-fail \
        '"libsubid.so."' '"${pkgs.shadow}/lib/libsubid.so."'
    '';

    ldflags = [
      "-s"
      "-w"
      # lazy binding: the NVIDIA toolkit code links against symbols it dlopen()s
      "-extldflags '-Wl,--export-dynamic,--unresolved-symbols,ignore-in-object-files,-z,lazy'"
      "-linkmode external"
      "-X github.com/containers/toolbox/pkg/version.currentVersion=${version}"
    ];

    # the tests need podman and container images
    doCheck = false;

    postInstall = ''
      # Completions come from `go run . completion`, like upstream does it, but
      # there is no /sys/fs/cgroup in the sandbox for its start-up probe.
      substituteInPlace cmd/root.go --replace-fail \
        'return fmt.Errorf("failed to get the cgroups version: %w", err)' \
        'cgroupsVersion = 2'
      for sh in bash fish zsh; do
        go run -ldflags '-extldflags "-Wl,-z,lazy"' . completion $sh > toolbox.$sh
      done
      installShellCompletion --cmd toolbox toolbox.{bash,fish,zsh}

      cd ..
      for d in doc/*.md; do go-md2man -in "$d" -out "''${d%.md}"; done
      installManPage doc/*.[1-9]
      install -Dm644 profile.d/toolbox.sh -t $out/share/profile.d
      install -Dm644 data/tmpfiles.d/toolbox.conf $out/lib/tmpfiles.d/toolbox.conf
    '';

    meta = {
      homepage = "https://containertoolbx.org";
      description = "Tool for containerized command line environments on Linux";
      license = lib.licenses.asl20;
      mainProgram = "toolbox";
      platforms = lib.platforms.linux;
    };
  };
in
{
  virtualisation.podman = {
    enable = true;
    # let containers resolve each other by name on the default network
    defaultNetwork.settings.dns_enabled = true;
    autoPrune.enable = true;
  };

  environment.systemPackages = [ toolbx ];
  # /run/host -> / and /run/media, as upstream expects
  systemd.tmpfiles.packages = [ toolbx ];
  # bind-mounted into every toolbx: MOTD and prompt inside the container
  environment.etc."profile.d/toolbox.sh".source = "${toolbx}/share/profile.d/toolbox.sh";
  # The host binary is bind-mounted into each container at /usr/bin/toolbox.
  # Point it at a stable path, not a store path that an upgrade + GC removes.
  environment.sessionVariables.TOOLBOX_PATH = "/run/current-system/sw/bin/toolbox";
}
