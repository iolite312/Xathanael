{
  inputs,
  config,
  impurity,
  ...
}:
{
  imports = [
    inputs.dms.homeModules.dank-material-shell
    inputs.dms-plugin-registry.nixosModules.default
  ];

  programs.dank-material-shell = {
    enable = true;
    systemd.enable = false;

    enableSystemMonitoring = true;
    enableVPN = false;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    enableCalendarEvents = true;

    plugins = {
      modernClock = {
        enable = true;
      };
      calculator = {
        enable = true;
      };
    };
  };

  xdg.configFile."DankMaterialShell/settings.json" = {
    source = impurity.link ./settings.json;
  };
}
