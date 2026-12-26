{
  lib,
  config,
  inputs,
  ...
}:
let
  cfg = config.my;
in
{
  options.my =
    let
      inherit (lib) mkOption types;
    in
    {
      hostName = mkOption {
        type = types.str;
      };
      openFirewall = mkOption {
        type = types.bool;
        default = false;
      };
    };

  config = {
    programs = {
      nix-ld.enable = true;
      git.enable = true;
      neovim.enable = true;
      zsh.enable = true;

      # 1Password のデスクトップアプリ連携 (op が GUI と通信する経路) は、
      # 接続元プロセスの effective GID が onepassword-cli グループであることを
      # SO_PEERCRED で検証する。素の `_1password-cli` では GID が users のままなので
      # アプリ側が "invalid group attempted to connect" で接続を切る。
      # このモジュールが onepassword-cli グループ (GID 31002) の作成と
      # /run/wrappers/bin/op (setgid) を用意する。
      _1password.enable = true;
    };

    time.timeZone = "Asia/Tokyo";

    networking = {
      networkmanager.enable = lib.mkDefault true;

      nameservers = [
        "8.8.8.8"
        "4.4.4.4"
      ];

      hostName = cfg.hostName;

      firewall = {
        enable = lib.mkDefault true;
        allowedTCPPorts = [
          # 8554 # audio-sharing
        ];
      };
    };

    boot = {
      loader = {
        systemd-boot = {
          enable = true;
          editor = false;
          configurationLimit = 5;
        };
        timeout = 3;
        efi.canTouchEfiVariables = true;
      };
    };

    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
      LC_CTYPE = "en_US.UTF-8";
      LC_ALL = "en_US.UTF-8";
    };

    security.polkit.enable = true;

    sops = {
      secrets = {
        github_pat = { };
      };

      templates = {
        "extra-nix-config" = {
          owner = "satler";
          mode = "0400";
          content = ''
            extra-access-tokens = github.com=${config.sops.placeholder.github_pat}
          '';
        };
      };
    };

    nix = {
      # package = pkgs.lix;

      registry = {
        nixpkgs.flake = inputs.nixpkgs;
      };

      settings = {
        trusted-users = [
          "root"
          "satler"
        ];
        auto-optimise-store = true;
        experimental-features = [
          "nix-command"
          "flakes"
        ];

        trusted-substituters = [
          "https://ezkea.cachix.org"
          "https://ghostty.cachix.org"
          "https://hyprland.cachix.org"
          "https://miso-haskell.cachix.org"
          "https://nix-community.cachix.org"
          "https://nix-gaming.cachix.org"
          "https://numtide.cachix.org"
          "https://satler.cachix.org"
        ];
        trusted-public-keys = [
          "ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="
          "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
          "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
          "miso-haskell.cachix.org-1:6N2DooyFlZOHUfJtAx1Q09H0P5XXYzoxxQYiwn6W1e8="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4="
          "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE="
          "satler.cachix.org-1:qPh5WfP6bZGq/dGK4DsoYRfZqbDAxPwO9l8v+x+ET04="
        ];
        # 自宅サーバーの Attic バイナリキャッシュ (Tailscale 経由)。
        # 到達できない場合でも通常のビルドを止めない。
        extra-substituters = [
          "https://atticd.tail6dec36.ts.net/main"
        ];
        extra-trusted-public-keys = [
          "main:36Y3pfnDspyS+UjDobIlusRCTX5lnIraicRSxN6DAIo="
        ];
        # fallback が効くまで既定では 5 回リトライ + connect-timeout 分待つため、
        # 到達不能時は短時間で打ち切って通常ビルドへ戻す。
        fallback = true;
        connect-timeout = 3;
        filetransfer-retry-attempts = 1;
        stalled-download-timeout = 30;
      };

      extraOptions = ''
        !include ${config.sops.templates."extra-nix-config".path}
      '';

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };
    };
  };
}
