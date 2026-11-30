{ config, pkgs, lib, inputs, ... }:
let
  # Obsidian 1.15.1 crashes on startup with Electron 45.4.1 (TypeError reading
  # 'origin' in main.js). Run it on an older Electron until that is sorted out.
  # Change this one string to try another version, for example "electron_43".
  # Check that it exists first: nix eval nixpkgs#electron_44.version
  obsidianElectron = "electron_44";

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
      obsidian = prev.obsidian.override {
        electron = final.${obsidianElectron};
      };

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
    obsidian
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
    inputs.nix-software-center.packages.${pkgs.stdenv.hostPlatform.system}.nix-software-center
    wl-clipboard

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