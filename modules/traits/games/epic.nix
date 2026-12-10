{
  flake = {

    nixosModules.default =
      {
        config,
        lib,
        ...
      }:

      let
        cfg = config.traits.epic;
      in
      {
        options.traits.epic = {
          enable = lib.mkEnableOption "Epic Games Launcher" // {
            default = false;
          };
        };

        config = lib.mkIf cfg.enable {
          nixpkgs.config.allowUnfreePackages = [ "epic-games-launcher" ];
        };
      };

    homeModules.default =
      {
        nixosConfig,
        lib,
        pkgs,
        ...
      }:

      let
        cfg = nixosConfig.traits.epic;
      in
      {
        config = lib.mkIf cfg.enable {
          home.packages = [ pkgs.epic-games-launcher ];
        };
      };
  };
}
