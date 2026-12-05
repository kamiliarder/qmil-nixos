{ self, inputs, ... }: {
  flake.nixosModules.driftwm = { config, pkgs, ... }: {
    imports = [ inputs.driftwm.nixosModules.default ];

    programs.driftwm.enable = true;

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
      config.common.default = [ "wlr" "gtk" ];
    };
  };
}
