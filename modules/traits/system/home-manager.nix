{
  self,
  inputs,
  ...
}:

{
  imports = [
    inputs.home-manager.flakeModules.home-manager
  ];

  flake.nixosModules.default =
    {
      config,
      lib,
      box ? null,
      ...
    }:

    let
      cfg = config.traits.home-manager;
    in
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager
      ];

      options.traits.home-manager = {
        enable = lib.mkEnableOption "Home Manager" // {
          default = true;
        };
      };

      config = lib.mkIf cfg.enable {

        assertions = [
          {
            assertion = box.userName != "";
            message = "userName not defined.";
          }
        ];

        home-manager = {

          extraSpecialArgs = { inherit box; };
          backupFileExtension = "backup";
          overwriteBackup = true;
          verbose = true;
          useGlobalPkgs = true;
          useUserPackages = true;

          users.${box.userName or "alice"}.imports = [
            self.homeModules.default

            # REVIEW: drop when Home Manager catches up to track 27.05
            { home.enableNixpkgsReleaseCheck = false; }
          ]
          ++ box.extraHomeModules;
        };
      };
    };
}
