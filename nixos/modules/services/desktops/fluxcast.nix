{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.fluxcast;
in
{
  meta.maintainers = with lib.maintainers; [ kpbaks ];

  options.services.fluxcast = {
    enable = lib.mkEnableOption "the FluxCast tray service" // {
      description = ''
        Whether to start the FluxCast tray for every graphical user. The tray
        starts device discovery immediately. The desktop session must activate
        `graphical-session.target`, provide its graphical and user bus
        environment, and support an AppIndicator-compatible system tray.

        Capture permissions, network and firewall access, and Wi-Fi Direct
        setup must be configured separately. Screen capture may require
        interactive portal consent. The optional wpa_supplicant backend may
        require sudo, which cannot prompt without a terminal.
      '';
    };
    package = lib.mkPackageOption pkgs "fluxcast" { };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.user.services.fluxcast = {
      description = "FluxCast tray";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      environment.PATH = lib.mkForce null;
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} --tray";
        Restart = "on-failure";
      };
    };
  };
}
