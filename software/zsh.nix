# zsh + prompt/plugins. The user's .zshrc/.p10k.zsh come from the dotfiles repo (home-manager),
# and source the plugins from /run/current-system/sw/share, which is populated here.
{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    shellAliases = {
      renix = "nixos-rebuild switch --sudo --flake /home/bsahin/nixos";
      renix-boot = "nixos-rebuild boot --sudo --flake /home/bsahin/nixos";
      nixup = "cd /home/bsahin/nixos && nix flake update && nixos-rebuild switch --sudo --flake .; cd -"; 
    };
  };
  environment.systemPackages = with pkgs; [
    zsh
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-powerlevel10k
  ];
  environment.pathsToLink = [
    "/share/zsh-autosuggestions"
    "/share/zsh-syntax-highlighting"
    "/share/zsh-powerlevel10k"
  ];

  home-manager.users.bsahin = { dotfiles, ... }: {
    home.file.".zshrc".source = "${dotfiles}/zsh/.zshrc";
    home.file.".p10k.zsh".source = "${dotfiles}/p10k/.p10k.zsh";
  };
}
