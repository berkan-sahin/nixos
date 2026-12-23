# Command-line tools, no GUI required
{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    vim wget curl
    neovim
    tmux
    rclone rsync
    zip unzip rar
    btop
    stow eza fastfetch
    gh git-credential-manager
    gcc clang
    emacs-nox ripgrep fd coreutils

    # terminfo for terminals used to ssh in
    kitty.terminfo
    ghostty.terminfo
  ];

  # system-wide /etc/gitconfig: use Git Credential Manager as the credential helper
  programs.git = {
    enable = true;
    config.credential = {
      helper = "${pkgs.git-credential-manager}/bin/git-credential-manager";
      # keyring (KWallet via Secret Service) on desktops, in-memory cache on headless hosts
      credentialStore = if config.services.graphical-desktop.enable then "secretservice" else "cache";
    };
  };
}
