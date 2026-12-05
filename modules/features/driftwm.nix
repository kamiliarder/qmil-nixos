{ self, inputs, ... }: {
  flake.nixosModules.driftwm = { config, pkgs, ... }: {
    imports = [ inputs.driftwm.nixosModules.default ];

    programs.driftwm.enable = true;

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
      config.driftwm = {
        default = [ "gtk" ];
            "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
            "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      };
    };

    environment.systemPackages = [ pkgs.fuzzel ];
  };
}
