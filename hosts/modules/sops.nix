{ config, ... }:
let
  secretHome = ../../secrets;
  secrets = "${secretHome}/secrets.yaml";
in
{
  sops = {
    defaultSopsFile = secrets;
    age.keyFile = "/home/satler/.config/sops/age/keys.txt";

    secrets = {
      latitude = { };
      longitude = { };
      irc_satler = {
        owner = "satler";
      };
      paseo_password = { };
      # RustXNG の exaapi エンジン用 Exa API キー。
      EXA_KEY = {
        owner = "satler";
      };
    };

    templates.paseoEnv = {
      content = ''
        PASEO_PASSWORD=${config.sops.placeholder.paseo_password}
      '';
    };

    # rustxng サービスと、DSH の MCP クライアント用ラッパーが読む。
    templates.rustxngEnv = {
      owner = "satler";
      content = ''
        EXA_API_KEY=${config.sops.placeholder.EXA_KEY}
      '';
    };

    templates.sunsetr-geo = {
      # sunsetr の日の出/日の入り計算用
      owner = "satler";
      path = "/home/satler/.config/sunsetr/geo.toml";
      content = ''
        latitude = ${config.sops.placeholder.latitude}
        longitude = ${config.sops.placeholder.longitude}
      '';
    };
  };
}
