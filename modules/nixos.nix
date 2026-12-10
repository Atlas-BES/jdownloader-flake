{
  config,
  lib,
  pkgs,
  defaultPackage,
}:

let
  cfg = config.programs.jdownloader2;
in
{
  options.programs.jdownloader2 = {
    enable = lib.mkEnableOption "the JDownloader 2 download manager";

    package = lib.mkOption {
      type = lib.types.package;
      default = defaultPackage;
      defaultText = lib.literalExpression "inputs.jdownloader2.packages.\${pkgs.stdenv.hostPlatform.system}.jdownloader2";
      description = "The JDownloader 2 package to install.";
    };

    headless = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Run JDownloader without a graphical interface, for example on a
        server controlled through MyJDownloader. Uses the package's
        `headless` override when the default package is in use.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      (
        if cfg.headless && cfg.package ? override then
          cfg.package.override { headless = true; }
        else
          cfg.package
      )
    ];
  };
}