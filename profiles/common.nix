{ pkgs, ... }: {
  imports = [ ../modules/nixos ];

  networking.networkmanager.enable = true;

  environment.sessionVariables = rec {
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_STATE_HOME = "$HOME/.local/state";
    XDG_BIN_HOME = "$HOME/.local/bin";
    PATH = [
      "${XDG_BIN_HOME}"
    ];

    CUDA_CACHE_PATH = "${XDG_CACHE_HOME}/nv";
    GTK_RC_FILES = "${XDG_CONFIG_HOME}/gtk-1.0/gtkrc";
    GTK2_RC_FILES = "${XDG_CONFIG_HOME}/gtk-2.0/gtkrc";

    NIXOS_OZONE_WL = 1;
    QT_IM_MODULES = "wayland;fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
  };

  environment.systemPackages = with pkgs; [
    bind
    iproute2
    inetutils
    nexttrace
    tcpdump

    _7zz
    tree
    unzip
    wget
    ripgrep
    fd
    git
    htop
    tealdeer

    nil
    nixd
    nixfmt

    bubblewrap
    distrobox
    compose2nix
    qemu_full
    quickemu

    nodejs
    pnpm
    uv
    python3
  ];

  virtualisation = {
    # https://wiki.nixos.org/wiki/Docker
    docker = {
      enable = true;
      autoPrune = {
        enable = true;
        dates = "daily";
      };
    };
    # https://wiki.nixos.org/wiki/Podman
    podman = {
      enable = true;
      dockerCompat = false;
    };
  };

  services.keyd = {
    enable = true;
    keyboards.default.settings.main.capslock = "esc";
  };

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "zh_CN.UTF-8";
    LC_IDENTIFICATION = "zh_CN.UTF-8";
    LC_MEASUREMENT = "zh_CN.UTF-8";
    LC_MONETARY = "zh_CN.UTF-8";
    LC_NAME = "zh_CN.UTF-8";
    LC_NUMERIC = "zh_CN.UTF-8";
    LC_PAPER = "zh_CN.UTF-8";
    LC_TELEPHONE = "zh_CN.UTF-8";
    LC_TIME = "zh_CN.UTF-8";
  };

  # https://wiki.nixos.org/wiki/Fonts
  fonts = {
    enableDefaultPackages = false;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans-static
      noto-fonts-cjk-serif-static
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
      nerd-fonts.caskaydia-mono
      nur.repos.xddxdd.plangothic-fonts
      (pkgs.callPackage ../pkgs/wenjin-mincho { })
    ];
    fontconfig = {
      enable = true;
      defaultFonts = {
        serif = [
          "Noto Serif"
          "Noto Serif CJK SC"
          "WenJin Mincho Plane 0"
          "WenJin Mincho Plane 2"
          "WenJin Mincho Plane 3"
          "CaskaydiaMono Nerd Font"
        ];
        sansSerif = [
          "Noto Sans"
          "Noto Sans CJK SC"
          "Plangothic P1"
          "Plangothic P2"
          "CaskaydiaMono Nerd Font"
        ];
        monospace = [
          "Consolas"
          "CaskaydiaMono Nerd Font"
          "Noto Sans Mono CJK SC"
        ];
      };
    };
    fontDir.enable = true;
  };

  # https://wiki.nixos.org/wiki/Nix-ld
  programs.nix-ld.enable = true;

  programs.nh.enable = true;

  # https://wiki.nixos.org/wiki/Storage_optimization
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings = {
    use-xdg-base-directories = true;
    # https://help.mirrorz.org/nix-channels/
    substituters = [
      "https://mirrors.ustc.edu.cn/nix-channels/store?priority=30"
    ];
    extra-substituters = [ "https://cache.numtide.com?priority=50" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
  nixpkgs.config.allowUnfree = true;
}
