{
  pkgs,
  lib,
  osConfig,
  ...
}:
let
  rustxng = pkgs.callPackage ../pkgs/rustxng.nix { };

  # sops が描画する環境ファイル。EXA_API_KEY を systemd サービスと
  # MCP クライアントの両方へ渡す唯一の経路。
  envFile = osConfig.sops.templates.rustxngEnv.path;
in
{
  # RustXNG は単一バイナリで HTTP API・Web UI・MCP を提供する。
  # 既定の設定を同梱しているので、--config なしで loopback の 29483 番に
  # バインドする。StateDirectory 配下で相対パスの索引ディレクトリ
  # (index-docs, index-wikipedia) を解決する。
  #
  # --profile full: standard は general カテゴリに一般 Web 検索エンジンを
  # 持たず (wikipedia / mwmbl / wiby など)、通常の語で検索すると
  # Wikipedia 程度しか返らない。full はそれに加えて yahoo japan, naver,
  # fynd, keenable と、EXA_API_KEY があれば exaapi を使う。full の一部は
  # 自動アクセスを規約で制限している検索元を含むため私的利用の範囲で使う。
  systemd.user.services.rustxng = {
    Unit = {
      Description = "RustXNG metasearch server";
      Documentation = [ "https://github.com/RustXNG/RustXNG" ];
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = "${lib.getExe rustxng} --profile full --bind 127.0.0.1 --port 29483";
      EnvironmentFile = envFile;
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

  # DSH の MCP クライアント（バンドル @local/rustxng-mcp）が起動する。
  # stdio の MCP は HTTP サービスとは別プロセスなので、プロファイルと
  # Exa のキーをここで揃える。
  home.file.".local/bin/rustxng-mcp" = {
    executable = true;
    text = ''
      #!${pkgs.runtimeShell}
      # sops が描画した EXA_API_KEY を読み、full プロファイルで stdio MCP を起動する。
      if [ -r ${envFile} ]; then
        set -a
        . ${envFile}
        set +a
      fi
      RUSTXNG_PROFILE=full
      export RUSTXNG_PROFILE
      exec ${lib.getExe rustxng} mcp --profile full "$@"
    '';
  };
}
