# Command-line tools, no GUI required
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    vim wget curl
    neovim
    tmux
    rclone rsync
    zip unzip rar
    btop
    stow eza fastfetch
    git gh git-credential-manager
    gcc clang
    emacs-nox ripgrep fd coreutils

    # terminfo for terminals used to ssh in
    kitty.terminfo
    ghostty.terminfo
  ];
}
