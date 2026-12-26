{ pkgs, lib, ... }:
{
  # 自宅サーバーの Attic バイナリキャッシュへ、ローカルでビルドした
  # ストアパスを自動アップロードする。
  #
  # 認証トークンは `attic login main ...` が書き出す
  # ~/.config/attic/config.toml をそのまま使う (リポジトリには置かない)。
  home.packages = [ pkgs.attic-client ];

  systemd.user.services.attic-watch-store = {
    Unit = {
      Description = "Attic binary cache uploader (watch-store main)";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = "${lib.getExe pkgs.attic-client} watch-store main";
      Restart = "always";
      RestartSec = "30s";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
