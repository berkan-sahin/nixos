# NVIDIA GPU (no iGPU on this machine): proprietary driver, container toolkit, video decode
{ config, ... }:

{
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = false;
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  hardware.nvidia-container-toolkit.enable = true;

  # accelerated video decode (since this machine has no igpu)
  environment.variables.LIBVA_DRIVER_NAME = "nvidia";
  environment.variables.MOZ_DISABLE_RDD_SANDBOX = "1";
}
