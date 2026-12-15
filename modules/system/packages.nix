{ config, pkgs, lib, inputs, ... }:
let
  pythonEnv = pkgs.python3.withPackages (p: with p; [
    fiona
    geopandas
    matplotlib
    numpy
    pandas
    rasterio
    shapely
  ]);
in {
  nixpkgs.overlays = [
    (final: prev: {
      floorp-bin-unwrapped = prev.floorp-bin-unwrapped.overrideAttrs (oldAttrs: rec {
        version = "12.16.4";
        src = prev.fetchurl {
          url = "https://github.com/Floorp-Projects/Floorp/releases/download/v${version}/floorp-linux-x86_64.tar.xz";
          sha256 = "5192fcf1ac000e0f5e56d08cb088de799671958573d2fe5d42b8352f1599bdf7";
        };
        passthru = (oldAttrs.passthru or { }) // {
          libName = "floorp-bin-${version}";
        };
      });

      limo = prev.limo.overrideAttrs (oldAttrs: {
        postPatch = (oldAttrs.postPatch or "") + ''
          sed -i '1i #include <cstdint>' src/core/progressnode.h
          sed -i '1i #include <cstdint>' src/core/installer.h
          sed -i '1i #include <iomanip>' src/core/versionchangelog.h
        '';
      });

      reaper-reapack-extension = prev.reaper-reapack-extension.overrideAttrs (oldAttrs: {
        NIX_CFLAGS_COMPILE = (oldAttrs.NIX_CFLAGS_COMPILE or "") + " -Wno-error=deprecated";
      });

      reaper-sws-extension = prev.reaper-sws-extension.overrideAttrs (oldAttrs: {
        NIX_CFLAGS_COMPILE = (oldAttrs.NIX_CFLAGS_COMPILE or "") + " -std=c++17 -Wno-error";
      });

      polyglot = prev.polyglot.overrideAttrs (oldAttrs: {
        nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [ final.makeWrapper ];
        postInstall = (oldAttrs.postInstall or "") + ''
          wrapProgram $out/bin/PolyGlot \
            --prefix LD_LIBRARY_PATH : ${final.lib.makeLibraryPath [
              final.glib
              final.gtk3
              final.cairo
              final.pango
              final.gdk-pixbuf
              final.atk
              final.libGL
              final.libX11
              final.libXtst
              final.libXxf86vm
            ]}
        '';
      });
    })
  ];

  environment.systemPackages = with pkgs; [
    # --- Web & Communication ---
    brave
    floorp-bin
    stoat-desktop
    thunderbird
    vesktop
    zoom-us

    # --- Office, Notes & Productivity ---
    anki
    kdePackages.okular
    libreoffice
    onlyoffice-desktopeditors
    pdfarranger
    googleearth-pro
   (pkgs.symlinkJoin {
      name = "qgis-wrapped";
      paths = [
        (pkgs.qgis.override {
          extraPythonPackages = (ps: with ps; [
            matplotlib
            scipy
          ]);
        })
      ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/qgis \
          --set QT_QPA_PLATFORM xcb
      '';
    })

    # --- Graphics & Design ---
    gimp
    imgbrd-grabber
    inkscape
    krita
    pinta
    aseprite
    birdfont

    # --- Media, Audio & TTS ---
    alsa-utils
    chromaprint
    ffmpeg
    feishin
    mpv
    picard
    puddletag
    speechd
    spotatui
    newsflash
    (symlinkJoin {
      name = "carla-wrapped";
      paths = [ carla ];
      buildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/carla \
          --prefix LD_LIBRARY_PATH : "${pipewire.jack}/lib:${lib.makeLibraryPath config.programs.nix-ld.libraries}"
      '';
    })
    qpwgraph
    pipewire.jack

    # --- Gaming & Launchers ---
    gargoyle
    heroic
    lutris
    mudlet
    r2modman
    (prismlauncher.override {
      jdks = [
        temurin-bin-8
        temurin-bin-17
        temurin-bin-21
      ];
    })
    waydroid
    beammp-launcher
    (appimageTools.wrapType2 {
      pname = "nexus";
      version = "local";
      src = ../../apps/Nexus-x86_64.appimage;
    })

    # --- Gaming Utilities & Compatibility ---
    gamescope
    mangohud
    limo
    protonup-qt
    wine
    winetricks

    # --- Text Editors & IDEs ---
    emacs
    geany
    helix
    micro
    neovim
    vscodium

    # --- Development & Languages ---
    android-tools
    git
    jq
    pythonEnv
    python3Packages.virtualenv
    temurin-bin
    racket
    nim
    nimble
    nimlsp
    sqlite
    pcre2

    # --- Terminal Core & CLI Utilities ---
    fish
    htop
    innoextract
    ouch
    starship
    wezterm
    wget

    # --- Terminal Candy (Visuals) ---
    asciiquarium
    cava
    cbonsai
    fastfetch
    lavat
    tenki
    unimatrix

    # --- System Management & GUI Tools ---
    fsearch
    fd
    inputs.nix-software-center.packages.${pkgs.stdenv.hostPlatform.system}.nix-software-center
    wl-clipboard
    bulky

    # --- Disk, Hardware & Boot ---
    efibootmgr
    glmark2
    gparted
    grub2_efi
    ntfs3g
    os-prober
    parted
    pciutils

    # --- Networking & P2P ---
    dnsmasq
    iptables
    ookla-speedtest
    qbittorrent
    sshfs
    syncthing

    # --- Conlang ---
    praat
    polyglot
    fontforge-gtk
    python3Packages.fonttools
    python3Packages.fontforge
    harfbuzz
  ];
}