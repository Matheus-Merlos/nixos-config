{ config, pkgs, inputs, ... }:

let
  defaultLocale = "pt_BR.UTF-8";
  starRailTheme = pkgs.fetchFromGitHub {
    owner = "voidlhf";
    repo = "StarRailGrubThemes";
    rev = "20250927-065308";
    sha256 = "sha256-UfFDYB6VKMF5OPoDSNDhzEoC1EDcpC34C+ebQvjLuvU=";
  };

  gnomeExtensions = with pkgs.gnomeExtensions; [
    dash-to-dock
    blur-my-shell
    user-themes
    just-perfection
    open-bar
    logo-menu
    freon
  ];

  arial = pkgs.runCommand "arial" {} ''
    mkdir -p $out/share/fonts/truetype
    cp -r ${./fonts/arial}/* $out/share/fonts/truetype/
  '';

  codecPro = pkgs.runCommand "codec-pro" {} ''
    mkdir -p $out/share/fonts/truetype
    cp -r ${./fonts/codec-pro}/* $out/share/fonts/truetype/
  '';

  syncopate = pkgs.runCommand "syncopate" {} ''
    mkdir -p $out/share/fonts/truetype
    cp -r ${./fonts/syncopate}/* $out/share/fonts/truetype/
  '';
in
{
  imports = [];
  system.stateVersion = "25.05";

  # Bootloader.
  boot.loader = {
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      theme = "${starRailTheme}/assets/themes/Evernight";
    };
    efi.canTouchEfiVariables = true;
  };
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking = {
    hostName = "nixos";
    networkmanager = {
      enable = true;
    };
    extraHosts = ''
      157.245.184.9 sigacad.com.br
    '';
  };

  nixpkgs.config.allowUnfree = true;


  time.timeZone = "America/Sao_Paulo";

  i18n = {
    defaultLocale = defaultLocale;
    extraLocaleSettings = {
      LC_ADDRESS = defaultLocale;
      LC_IDENTIFICATION = defaultLocale;
      LC_MEASUREMENT = defaultLocale;
      LC_MONETARY = defaultLocale;
      LC_NAME = defaultLocale;
      LC_NUMERIC = defaultLocale;
      LC_PAPER = defaultLocale;
      LC_TELEPHONE = defaultLocale;
      LC_TIME = defaultLocale;
    };
  };

  services.xserver = {
    enable = true;
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
    xkb = {
      layout = "br";
      variant = "";
    };
  };

  console.keyMap = "br-abnt2";

  services.bootvine = {
    colors.tree.running-marker = 11;
  };
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users.matheus = {
    isNormalUser = true;
    description = "matheus";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
  };
  home-manager.users.matheus = {
    imports = [ ../../users/matheus/matheus.nix ];
  };

  home-manager.backupFileExtension = "backup";

  virtualisation.docker = {
    enable = true;
  };

  fonts.packages = with pkgs; [
    codecPro
    arial
    syncopate
  ];

  environment.systemPackages = gnomeExtensions ++ (with pkgs; [
    firefox
    kitty
    fish
    tmux

    fastfetch

    youtube-music

    lm_sensors
    lazydocker
    git
    vscode
    jetbrains.idea-oss
    discord
    btop
    tree
    zip
    unzip
    gcc

    # Para desenvolvimento
    uv
    kind
    kubectl
    helm
    k9s
    openjdk25
    nodejs_22
    terraform
    terraformer
    tfswitch
    awscli2
    python314
    go
    gopls
    go-tools
    delve
    swi-prolog
    insomnia
    onlyoffice-desktopeditors
    claude-code
    openspec
    github-cli

    kubernetes-helm
    gnumake

    jq

    # Para estudos
    obsidian

    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav

    gnome-tweaks

    conky

    obs-studio
    vlc

    telegram-desktop
    steam

    checkov
    gitleaks
    semgrep
    trivy
  ]);

  environment.gnome.excludePackages = with pkgs; [
    geary
    gnome-contacts
    gnome-weather
    gnome-clocks
    gnome-maps
    gnome-music
    totem
    gnome-calendar
    gnome-tour
    epiphany
    yelp
    gnome-connections
    snapshot
    simple-scan
    baobab
    gnome-logs
  ];

  programs = {
    steam = {
      enable = true;
      dedicatedServer.openFirewall = true;

      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };

    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        # .NET
        icu
        openssl
        zlib
        krb5
        stdenv.cc.cc.lib
        # SkiaSharp / Avalonia
        fontconfig
        freetype
        expat
        libGL
        xorg.libX11
        xorg.libICE
        xorg.libSM
        xorg.libXcursor
        xorg.libXrandr
        xorg.libXi
        xorg.libXext
        xorg.libXrender
        # certificados do navegador
        nss
        nspr
      ];
    };
  };
}
