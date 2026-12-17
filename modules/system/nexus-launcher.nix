{ pkgs, ... }:
let
  version = "0.6.2";
  src = pkgs.fetchurl {
    url = "https://github.com/domsvoboda/nexus-launcher/releases/download/native-v${version}/Nexus-x86_64.AppImage";
    hash = "sha256-FLxoRTYdpsPnPDABZbGiJV6y24MJt2yp0cv7UC7l1ew=";
  };
  appimage = pkgs.runCommand "Nexus-${version}.AppImage" { } ''
    install -Dm755 ${src} $out
  '';
in {
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "nexus-launcher" ''
      exec ${appimage} "$@"
    '')
  ];
}