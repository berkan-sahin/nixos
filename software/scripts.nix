# personal scripts (~/.local/bin) from the dotfiles repo
{
  home-manager.users.bsahin = { dotfiles, ... }: {
    home.file.".local/bin" = {
      source = "${dotfiles}/misc-scripts/.local/bin";
      recursive = true;
    };
  };
}
