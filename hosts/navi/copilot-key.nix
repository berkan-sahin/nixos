# Remap the Copilot key to Right Ctrl. The firmware sends it as LeftShift+LeftMeta+F23,
# so keyd catches that chord on the built-in keyboard and turns it into a real Right Ctrl.
{ ... }:

{
  services.keyd = {
    enable = true;
    keyboards.internal = {
      ids = [ "0001:0001" ]; # AT Translated Set 2 keyboard
      settings.main = {
        "leftshift+leftmeta+f23" = "rightcontrol";
      };
    };
  };
}
