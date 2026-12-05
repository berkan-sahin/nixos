# Immich with GPU-accelerated machine learning in a CUDA container
{ config, ... }:

{
  services.immich = {
    enable = true;
    port = 2283;
    host = "0.0.0.0";
    openFirewall = true;
    mediaLocation = "/mnt/Ironwolf/srv/immich";
    accelerationDevices = null; # give access to all the gpus
    machine-learning.enable = false; # replaced by the container below
  };

  users.users.immich.extraGroups = [ "video" "render" ];

  systemd.tmpfiles.rules = [
    "d /var/lib/immich-ml-cache 0755 root root -"
  ];

  virtualisation.oci-containers.containers.immich-ml = {
    image = "ghcr.io/immich-app/immich-machine-learning:v${config.services.immich.package.version}-cuda";
    ports = [ "127.0.0.1:3003:3003" ];
    volumes = [ "/var/lib/immich-ml-cache:/cache" ];
    extraOptions = [ "--device=nvidia.com/gpu=all" ];
  };
}
