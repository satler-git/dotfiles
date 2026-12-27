{ config, ... }:
{
  sops.secrets.beszel_hub_key = { };
  sops.secrets.beszel_token = { };

  sops.templates."beszel-agent-env" = {
    content = ''
      KEY=${config.sops.placeholder.beszel_hub_key}
      TOKEN=${config.sops.placeholder.beszel_token}
    '';
    owner = "root";
    group = "root";
    mode = "0400";
  };

  services.beszel.agent = {
    enable = true;
    environment = {
      HUB_URL = "https://beszel.tail6dec36.ts.net";
      # WebSocket 接続のみにし、laptop 側の 45876/tcp は開けない。
      DISABLE_SSH = "true";
      GPU_COLLECTOR = [ "amd_sysfs" ];
      # ルートとは別の btrfs (/home) もディスク使用量・I/O の対象にする。
      EXTRA_FILESYSTEMS = "/home__home";
    };
    environmentFile = config.sops.templates."beszel-agent-env".path;
    smartmon.enable = true;
  };

  systemd.services.beszel-agent = {
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
  };
}
