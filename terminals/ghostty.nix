# ghostty (config itself is stowed from ~/dotfiles)
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.ghostty ];
}
