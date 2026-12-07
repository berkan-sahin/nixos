# Terminal emulators (GUI hosts)
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [ kitty ghostty ];
}
