{ pkgs, ... }:

{
  services.samba = {
    package = pkgs.samba4Full;
    usershares.enable = true;
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "security" = "user";
        "server min protocol" = "NT1";
        "fruit:metadata" = "stream";
        "fruit:model" = "MacSamba";
        "fruit:veto_appledouble" = "no";
        "fruit:wipe_intentionally_left_blank_rfork" = "yes";
        "fruit:delete_empty_adfiles" = "yes";
      };
      "Ironwolf" = {
        "path" = "/mnt/Ironwolf";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "vfs objects" = "catia fruit streams_xattr";
        "fruit:time machine" = "yes";
        # "fruit:time machine max size" = "700G";
        "create mask" = "0644";
        "directory mask" = "0755";
        "force user" = "bsahin";
        "force group" = "users";
      };
    };
  };

  # network discovery for Windows clients
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
