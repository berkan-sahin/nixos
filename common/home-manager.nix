# home-manager as a NixOS module (user configs are declared next to the feature they belong to).
#
# Helpers available to every home-manager module of the user:
#   dotfiles          pinned ~/dotfiles repo (flake input), read-only store path
#   dotfilesLive sub  out-of-store symlink to ~/dotfiles/<sub>, for files programs rewrite
{ inputs, ... }:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    extraSpecialArgs = { inherit inputs; };

    sharedModules = [
      ({ config, ... }: {
        _module.args = {
          dotfiles = inputs.dotfiles;
          dotfilesLive = sub:
            config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/${sub}";
        };
      })
    ];

    users.bsahin.home.stateVersion = "26.11";
  };
}
