{ config, pkgs, ... }:

{
  # networking.hostName is host-specific — set in hosts/<host>/configuration.nix
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Connectivity
  services.openssh.enable = true;

  # Bluetooth (BlueZ)
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # Exposes battery levels to Plasma
      };
    };
  };

  # Syncthing
  services.syncthing = {
    enable = true;
    user = "rowan";
    group = "users";
    configDir = "/home/rowan/.config/syncthing";
    dataDir = "/home/rowan/Documents";
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 60723 12345 42420];
    allowedUDPPorts = [ 60723 12345 42420];
  };

  # Network proxy
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
}
