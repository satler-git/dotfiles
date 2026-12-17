{ pkgs, ... }:
let
  skills = pkgs.callPackage ../pkgs/elyx-skills.nix { };
in
{
  # Agent Skills 形式の elyx / elyx-code を Claude Code と ~/.agents を読む
  # エージェント (Codex など) から使えるようにする。elyx スキルは CLI の
  # `elyx` コマンドを前提にするため、CLI は pkgs.nix で別途導入している。
  home.file = {
    ".agents/skills/elyx".source = "${skills}/share/elyx/skills/elyx";
    ".agents/skills/elyx-code".source = "${skills}/share/elyx/skills/elyx-code";
    ".claude/skills/elyx".source = "${skills}/share/elyx/skills/elyx";
    ".claude/skills/elyx-code".source = "${skills}/share/elyx/skills/elyx-code";
  };
}
