{
  description = "Configuration flake for my NixOS machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    vrgb = {
      url = "github:vrgb-dev/vrgb/v1.1.0";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    toolbx = {
      url = "github:containers/toolbox/0.4";
      flake = false;
    };
    dotfiles = {
      url = "github:berkan-sahin/dotfiles";
      flake = false;
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, ... }:
    let
      mkHost = modules: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        inherit modules;
      };
    in
    {
      nixosConfigurations = {
        # main machine, laptop
        navi = mkHost [
          # host-specific (hardware only)
          ./hosts/navi/default.nix
          ./hosts/navi/hardware-configuration.nix
          ./hosts/navi/battery-limit.nix
          ./hosts/navi/bluetooth.nix
          ./hosts/navi/howdy.nix
          ./hosts/navi/vrgb.nix
          ./hosts/navi/copilot-key.nix

          # peripheral hardware (could be used by multiple hosts)
          ./hardware/drawing-tablet.nix

          # shared base
          ./common/base.nix
          ./common/locale.nix
          ./common/home-manager.nix
          ./misc/nerd-fonts.nix

          # users
          ./users/bsahin.nix

          # desktop environment
          ./desktop/ime.nix # input method settings
          ./desktop/plasma.nix

          # services
          ./srv/tailscale.nix
          ./srv/ssh.nix
          ./srv/syncthing.nix

          # software
          ./software/audio.nix
          ./software/cli-tools.nix
          ./software/creative.nix
          ./software/editors.nix # VSCode, emacs
          ./software/flatpak.nix
          ./software/gaming.nix # steam
          ./software/gparted.nix
          ./software/latex.nix
          ./software/doom.nix
          ./software/media.nix # multimedia
          ./software/mpd.nix
          ./software/neovim.nix
          ./software/printing.nix
          ./software/productivity.nix # email, slack, zoom etc.
          ./software/scripts.nix
          ./software/slop.nix # ai slop
          ./software/tmux.nix
          ./software/winbox.nix
          ./software/zathura.nix
          { my.llm.enable = true; my.llm.npu.enable = true; } # local qwen3-coder (iGPU) + NPU helper
          ./terminals/kitty.nix
          ./terminals/ghostty.nix
          ./terminals/foot.nix
          ./software/virtualization.nix # KVM, QEMU, etc.
          ./software/toolbx.nix # podman + toolbx from upstream
          ./software/zen-browser.nix # browser
          ./software/zsh.nix # zsh + extensions

          # toolchains
          ./toolchains/rust.nix
        ];

        # """homeserver"""
        usagi = mkHost [
          # host-specific (hardware only)
          ./hosts/usagi/default.nix
          ./hosts/usagi/hardware-configuration.nix
          ./hosts/usagi/nvidia.nix
          ./hosts/usagi/ironwolf.nix
          ./hosts/usagi/users.nix

          # shared base
          ./common/base.nix
          ./common/locale.nix
          ./common/home-manager.nix

          # users
          ./users/bsahin.nix

          # services
          ./srv/tailscale.nix
          ./srv/ssh.nix
          ./srv/syncthing.nix
          ./srv/samba.nix
          ./srv/docker.nix
          ./srv/immich.nix
          ./srv/jellyfin.nix

          # software
          ./software/cli-tools.nix
          ./software/neovim.nix
          ./software/scripts.nix
          ./software/slop.nix # ai slop
          ./software/tmux.nix
          ./software/zsh.nix
        ];
      };
    };
}
