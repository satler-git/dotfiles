{ pkgs, ... }:
let
  theme = "catppuccin-frappe";
in
{
  stylix = {
    # Stylix の master はまだ release = 26.11 のまま (upstream の反映待ち) だが、
    # NixOS / Home Manager は 27.05 を使っているため警告を抑止する。
    # Stylix が 27.05 に対応したら削除する。
    enableReleaseChecks = false;

    homeManagerIntegration.followSystem = false;
    homeManagerIntegration.autoImport = true;

    enable = true;
    autoEnable = false;

    base16Scheme = "${pkgs.base16-schemes}/share/themes/${theme}.yaml";
  };
}
