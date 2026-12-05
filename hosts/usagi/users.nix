# usagi-specific additions on top of users/bsahin.nix (headless: no GUI packages)
{ config, lib, ... }:

{
  users.users."bsahin" = {
    extraGroups = [ "samba" "docker" ] ++ lib.optionals config.services.immich.enable [ "immich" ];
    packages = lib.mkForce [ ];
  };
}
