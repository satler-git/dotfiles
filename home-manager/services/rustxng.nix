{ pkgs, lib, ... }:
let
  rustxng = pkgs.callPackage ../pkgs/rustxng.nix { };
in
{
  # RustXNG は単一バイナリで HTTP API・Web UI・MCP を提供する。
  # 既定の設定を同梱しているので、--config なしで loopback の 29483 番に
  # バインドする。StateDirectory 配下で相対パスの索引ディレクトリ
  # (index-docs, index-wikipedia) を解決する。
  systemd.user.services.rustxng = {
    Unit = {
      Description = "RustXNG metasearch server";
      Documentation = [ "https://github.com/RustXNG/RustXNG" ];
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = "${lib.getExe rustxng} --bind 127.0.0.1 --port 29483";
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 15;
      Environment = [ "RUST_LOG=info" ];

      StateDirectory = "rustxng";
      WorkingDirectory = "%S/rustxng";

      # upstream の systemd ユニットに合わせたサンドボックス化。
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = "read-only";
      PrivateTmp = true;
      PrivateDevices = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      ProtectKernelLogs = true;
      ProtectClock = true;
      ProtectHostname = true;
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
        "AF_UNIX"
      ];
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      RestrictNamespaces = true;
      LockPersonality = true;
      MemoryDenyWriteExecute = true;
      SystemCallFilter = [
        "@system-service"
        "@known"
      ];
      SystemCallErrorNumber = "EPERM";
      CapabilityBoundingSet = "";
      AmbientCapabilities = "";
    };

    Install.WantedBy = [ "default.target" ];
  };
}
