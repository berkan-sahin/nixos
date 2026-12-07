# usagi: headless homeserver. Only hardware-tied settings live here; services are in srv/.
{ ... }:

{
  networking.hostName = "usagi";

  # Do not change; tied to the release this machine was first installed with.
  system.stateVersion = "26.05";
}
