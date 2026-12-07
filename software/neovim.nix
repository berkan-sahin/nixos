# neovim config from ~/dotfiles (live symlink: lazy.nvim rewrites lazy-lock.json)
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [ neovim tree-sitter nodejs gcc ripgrep fd ];

  # mason.nvim downloads prebuilt LSP servers/tools, which need a dynamic loader on NixOS
  programs.nix-ld.enable = true;

  home-manager.users.bsahin = { dotfilesLive, ... }: {
    xdg.configFile."nvim".source = dotfilesLive "neovim/.config/nvim";
  };
}
