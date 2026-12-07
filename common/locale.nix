# Per-host regional formats (dates, numbers, paper size, ...) on top of the shared defaultLocale
{ config, lib, ... }:

let
  cfg = config.my.locale;
  categories = [
    "ADDRESS" "IDENTIFICATION" "MEASUREMENT" "MONETARY" "NAME"
    "NUMERIC" "PAPER" "TELEPHONE" "TIME"
  ];
in
{
  options.my.locale.formats = lib.mkOption {
    type = lib.types.str;
    default = "en_US.UTF-8";
    description = "Locale used for all LC_* categories except messages/ctype.";
  };

  config.i18n.extraLocaleSettings =
    lib.genAttrs (map (c: "LC_${c}") categories) (_: cfg.formats);
}
