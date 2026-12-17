# Elyx の外部エージェント向け Agent Skills (elyx / elyx-code)。
# https://github.com/elyx-design/agents の v1.0.2 と同じコミットを固定する。
{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation {
  pname = "elyx-skills";
  version = "1.0.2";

  src = fetchFromGitHub {
    owner = "elyx-design";
    repo = "agents";
    rev = "6fe51e32a7b0ae9e32bb49a1a3fc0bb5f9c54b96";
    hash = "sha256-boQM7stNiZhb3oSEfBBLuLJpQOtn3NYVn73OKpyJbG0=";
  };

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/elyx/skills
    cp -r plugins/elyx/skills/elyx $out/share/elyx/skills/
    cp -r plugins/elyx/skills/elyx-code $out/share/elyx/skills/
    runHook postInstall
  '';

  meta = {
    description = "Agent Skills for working with Elyx .elyx design files";
    homepage = "https://github.com/elyx-design/agents";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
