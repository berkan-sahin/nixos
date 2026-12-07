# tmux config (with the vendored catppuccin plugin) from the dotfiles repo
{
  home-manager.users.bsahin = { dotfiles, ... }: {
    xdg.configFile."tmux".source = "${dotfiles}/tmux/.config/tmux";
  };
}
