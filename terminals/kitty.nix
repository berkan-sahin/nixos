# kitty (config itself is stowed from ~/dotfiles)
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.kitty ];
}
