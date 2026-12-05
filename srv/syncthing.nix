{
  services.syncthing = {
    enable = true;
    user = "bsahin";
    group = "users";
    dataDir = "/home/bsahin";
    configDir = "/home/bsahin/.local/state/syncthing";
    openDefaultPorts = true; # NOTE: does not open the GUI port
    guiAddress = "0.0.0.0:8384"; # by default syncthing only listens on localhost
  };

  # GUI port (the tailscale module only trusts the tailscale interface)
  networking.firewall.allowedTCPPorts = [ 8384 ];
}
