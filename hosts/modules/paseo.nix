{
  config,
  inputs,
  pkgs,
  ...
}:
let
  paseo = inputs.paseo.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # Android からは Tailscale 経由の直接接続。relay は使わない。
  tailscaleIp = "100.95.230.1";
  listen = "127.0.0.1:6767,${tailscaleIp}:6767";
in
{
  imports = [ inputs.paseo.nixosModules.paseo ];

  services.paseo = {
    enable = true;
    package = paseo;
    user = "satler";
    group = "users";
    dataDir = "/home/satler/.paseo";
    listenAddress = "127.0.0.1";
    port = 6767;
    inheritUserEnvironment = true;

    # Tailscale 内だけで待ち受けるため relay は無効化する。
    relay.enable = false;

    environment = {
      HOME = "/home/satler";
      # 上流モジュールの PASEO_LISTEN を上書きし、loopback と Tailscale IP の両方で待つ。
      PASEO_LISTEN = listen;
    };

    settings = {
      version = 1;
      pluginsEnabled = true;
      plugins.paseo-dsh-direct = {
        source = "directory";
        path = "${pkgs.paseo-dsh-direct}";
        enabled = true;
      };

      agents.providers.dsh-pi = {
        command = [ "${pkgs.deepseek-harness}/bin/dsh" ];
      };

      daemon = {
        listen = listen;
        relay.enabled = false;
        hostnames = [
          "localhost"
          ".localhost"
        ];
      };
    };
  };

  # Tailscale 経由の Android からの直接接続だけを許可する。
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 6767 ];

  # PASEO_PASSWORD は sops から環境変数として渡す (sops-nix が /run に描画する)。
  systemd.services.paseo.serviceConfig.EnvironmentFile = config.sops.templates.paseoEnv.path;
  systemd.services.paseo.after = [
    "network-online.target"
    "tailscaled.service"
  ];
  systemd.services.paseo.wants = [
    "network-online.target"
    "tailscaled.service"
  ];
}
