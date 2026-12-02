{
  config,
  pkgs,
  ...
}:
{
  programs.home-manager.enable = true;
  home.username = "errant";
  home.homeDirectory = "/home/errant";
  home.stateVersion = "26.05";
  home.sessionVariables = {
    CUDA_CACHE_PATH = "${config.xdg.cacheHome}/nv";
    GTK_RC_FILES = "${config.xdg.configHome}/gtk-1.0/gtkrc";
    GTK2_RC_FILES = "${config.xdg.configHome}/gtk-2.0/gtkrc";
  };

  imports = [
    ./shell
    ./flatpak.nix
  ];

  xdg = {
    enable = true;
    localBinInPath = true;
    autostart = {
      enable = true;
      readOnly = true;
      entries = [
        "${pkgs.kdePackages.yakuake}/share/applications/org.kde.yakuake.desktop"
        "${pkgs.bitwarden-desktop}/share/applications/bitwarden.desktop"
        "${pkgs.flameshot}/share/applications/org.flameshot.Flameshot.desktop"
      ];
    };
    configFile = {
      "pip/pip.conf".text = ''
        [global]
        index-url = https://mirrors.pku.edu.cn/pypi/web/simple
      '';
      "uv/uv.toml".text = ''
        [[index]]
        url = "https://mirrors.pku.edu.cn/pypi/web/simple"
        default = true
      '';
      "pixi/config.toml".text = ''
        [repodata-config]
        disable-zstd = true
        [mirrors]
        "https://conda.anaconda.org/conda-forge" = ["https://mirrors.pku.edu.cn/anaconda/cloud/conda-forge"]
        [pypi-config]
        index-url = "https://mirrors.pku.edu.cn/pypi/web/simple"
      '';
      "distrobox/distrobox.conf".text = ''
        container_manager="podman"
      '';
    };
    dataFile = {
      "fonts/windows".source = config.lib.file.mkOutOfStoreSymlink "/mnt/c/Windows/Fonts";
      "fcitx5/rime/default.custom.yaml".source = ./config/rime/default.custom.yaml;
      "fcitx5/rime/rime_ice.custom.yaml".source = ./config/rime/rime_ice.custom.yaml;
    };
  };

  home.packages = with pkgs; [
    telegram-desktop
    ookla-speedtest
    llm-agents.omp
    llm-agents.dsh
    llm-agents.chatgpt
    llm-agents.codex
    llm-agents.codex-acp
    llm-agents.claude-code
    llm-agents.claude-agent-acp
    llm-agents.antigravity-cli
    llm-agents.antigravity-hub
    llm-agents.paseo
    llm-agents.paseo-desktop
    (pkgs.buildFHSEnv {
      name = "pixi";
      runScript = "pixi";
      targetPkgs = pkgs: with pkgs; [ pixi ];
    })
    # (pkgs.callPackage ../pkgs/moore-perf-system { })
  ];

  services.syncthing.enable = true;
  systemd.user.services.syncthing.Service.Environment = [ "GODEBUG=netdns=go" ];
  services.ssh-agent.enable = true;

  systemd.user.services.dsh = {
    Unit.Description = "DeepSeek Harness web daemon";
    Service = {
      ExecStart = "${pkgs.llm-agents.dsh}/bin/dsh web --no-open --trusted-host nixos.airplane-micro.ts.net --public-url https://nixos.airplane-micro.ts.net/dsh/";
      WorkingDirectory = config.home.homeDirectory;
      Restart = "always";
    };
    Install.WantedBy = [ "default.target" ];
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Errant";
      email = "erigidissimus@gmail.com";
    };
  };

  programs.firefox = {
    enable = true;
    policies.Preferences = {
      "ui.key.menuAccessKey" = {
        Value = 0;
        Status = "locked";
      };
      "ui.key.menuAccessKeyFocuses" = {
        Value = false;
        Status = "locked";
      };
      "widget.gtk.global-menu.enabled" = {
        Value = true;
        Status = "locked";
      };
      "widget.gtk.global-menu.wayland.enabled" = {
        Value = true;
        Status = "locked";
      };
    };
  };

  programs.chromium = {
    enable = true;
    package = pkgs.unstable.chromium;
  };

  programs.vscode = {
    enable = true;
    package = pkgs.unstable.vscode;
    mutableExtensionsDir = true;
  };

  programs.codex = {
    enable = true;
    package = pkgs.llm-agents.codex;
  };

  programs.tmux = {
    enable = true;
    mouse = true;
    extraConfig = ''
      set -s extended-keys on
      set -s extended-keys-format csi-u
    '';
  };

  programs.zellij.enable = true;

  programs.gh.enable = true;

  programs.keepassxc = {
    enable = true;
    settings.Browser.UpdateBinaryPath = false;
  };

  programs.retroarch = {
    enable = true;
    cores = {
      melonds.enable = true;
      ppsspp.enable = true;
      swanstation.enable = true;
    };
    settings = { };
  };
}
