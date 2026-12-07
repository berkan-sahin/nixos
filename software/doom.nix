# doom emacs user config from ~/dotfiles (doom itself is cloned by hand to ~/.config/emacs; emacs comes from editors.nix)
{
  home-manager.users.bsahin = { dotfilesLive, ... }: {
    xdg.configFile."doom".source = dotfilesLive "doom-emacs/.doom.d";
  };
}
