# VSCode, full emacs (doom) and its dependencies
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [ vscode emacs ];
}
