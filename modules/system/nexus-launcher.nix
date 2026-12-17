{ pkgs, ... }:
let
  version = "0.6.2";
  nexus-launcher = pkgs.appimageTools.wrapType2 {
    pname = "nexus-launcher";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/domsvoboda/nexus-launcher/releases/download/native-v${version}/Nexus-x86_64.AppImage";
      hash = "sha256-FLxoRTYdpsPnPDABZbGiJV6y24MJt2yp0cv7UC7l1ew=";
    };
  };
in {
  environment.systemPackages = [ nexus-launcher ];
}