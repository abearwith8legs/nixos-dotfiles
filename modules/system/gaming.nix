{ config, pkgs, inputs, ... }:

{
  security.rtkit.enable = true;

  # Ensure gamescope and mangohud are available in systemPackages
  environment.systemPackages = with pkgs; [
    gamescope
    mangohud
  ];

  programs.rsi-launcher = {
    enable = true;

    preCommands = ''
      export DXVK_HUD=0
      export MANGOHUD=1
      export WINEDLLOVERRIDES="winemenubuilder.exe=d;nvapi=n;nvapi64=n;winewayland.drv=d"
    '';
  };
}
