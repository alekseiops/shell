{
  lib,
  config,
  ...
}: {
  options.programs.caelestia.enable = lib.mkEnableOption "Caelestia's NixOS PAM integration";

  config = lib.mkIf config.programs.caelestia.enable {
    security.pam.services.quickshell = {};
  };
}
