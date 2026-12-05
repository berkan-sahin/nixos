{
  virtualisation.docker.enable = true;
  # CDI, so containers can use the GPU
  virtualisation.docker.daemon.settings.features.cdi = true;
}
