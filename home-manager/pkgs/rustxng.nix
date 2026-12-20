# RustXNG (https://github.com/RustXNG/RustXNG) の公式 Linux リリースバイナリを
# Nix パッケージにする。配布物にはサーバーの rustxng のみが含まれ、
# rustxng-index / rustxng-wikidump は含まれない。
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  pname = "rustxng";
  version = "1.0.2";
  target = "x86_64-unknown-linux-musl";

  releaseUrl = file: "https://github.com/RustXNG/RustXNG/releases/download/v${version}/${file}";

  # 動的リンカを持たない musl の静的バイナリなので patchelf は不要。
  binary = fetchurl {
    url = releaseUrl "rustxng-v${version}-${target}";
    hash = "sha256-9X2wsd/uMI2Z7spHxMvAF+ngZeHBzGqIqfaDMdK/Hjw=";
  };

  licenseFile = fetchurl {
    url = releaseUrl "LICENSE";
    hash = "sha256-V8j/M8nAz8PvAOZQocyRDX7keai8UJ9skgmnwqETmdY=";
  };

  noticeFile = fetchurl {
    url = releaseUrl "NOTICE";
    hash = "sha256-sStIl7U83F6KR6lf6ZUo4C83r6mvHEMFKx72KtqYY3o=";
  };
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  src = binary;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 ${binary} $out/bin/${pname}
    install -Dm644 ${licenseFile} $out/share/doc/${pname}/LICENSE
    install -Dm644 ${noticeFile} $out/share/doc/${pname}/NOTICE

    runHook postInstall
  '';

  meta = {
    description = "Self-hosted metasearch and web extraction server for humans and AI agents";
    homepage = "https://github.com/RustXNG/RustXNG";
    license = lib.licenses.agpl3Plus;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
