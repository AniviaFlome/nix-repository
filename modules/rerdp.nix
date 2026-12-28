{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.rerdp;
  rerdpPackage =
    if cfg.patchedTigervnc && cfg.package ? override then
      cfg.package.override { withPatchedTigervnc = true; }
    else
      cfg.package;
in
{
  options.programs.rerdp = {
    enable = lib.mkEnableOption "ReRDP local multi-desktop session manager";

    package = lib.mkPackageOption pkgs "rerdp" { };

    patchedTigervnc = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Build and bundle TigerVNC patched with ReRDP's RelativePointer camera fix.";
    };

    desktop = lib.mkOption {
      type = lib.types.enum [
        "mate"
        "xfce"
        "cinnamon"
        "lxqt"
      ];
      default = "mate";
      description = "Desktop environment to make available for ReRDP sessions.";
    };

    tigervncMode = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "patched"
          "official"
        ]
      );
      default = null;
      description = ''
        Optional declarative value for `/etc/rerdp/tigervnc`.
        Leave `null` to let ReRDP manage this preference from Settings.
      '';
    };

    enableAccountsService = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable AccountsService so ReRDP can hide managed session accounts from login screens.";
    };

    enableFlatpak = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable Flatpak support for optional Cordial/Sober/Revolution Macro integration.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.users.mutableUsers;
        message = "programs.rerdp requires users.mutableUsers = true because ReRDP creates and deletes local session accounts.";
      }
    ];

    environment.systemPackages = [ rerdpPackage ];

    security.polkit.enable = true;

    services.xserver.desktopManager.mate.enable = lib.mkIf (cfg.desktop == "mate") true;
    services.xserver.desktopManager.xfce.enable = lib.mkIf (cfg.desktop == "xfce") true;
    services.desktopManager.cinnamon.enable = lib.mkIf (cfg.desktop == "cinnamon") true;
    services.xserver.desktopManager.lxqt.enable = lib.mkIf (cfg.desktop == "lxqt") true;

    services.accounts-daemon.enable = lib.mkIf cfg.enableAccountsService true;
    services.flatpak.enable = lib.mkIf cfg.enableFlatpak true;

    environment.etc."rerdp/tigervnc" = lib.mkIf (cfg.tigervncMode != null) {
      text = "${cfg.tigervncMode}\n";
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/rerdp 0755 root root -"
      "d /var/log/rerdp 0755 root root -"
    ];
  };
}
