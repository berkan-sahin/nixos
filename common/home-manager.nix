# home-manager as a NixOS module (user configs are declared next to the feature they belong to)
{ inputs, ... }:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.bsahin.home.stateVersion = "26.11";
  };
}
