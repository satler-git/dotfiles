# Elyx CLI (https://elyx.design/docs/ai/elyx-cli) の npm パッケージを Nix で
# 構築する。ネイティブ実行ファイルは Linux x64 用のみを同梱する。
# Node.js はランチャーと、elyx code の props 解析 (TypeScript) に使う。
{
  lib,
  stdenv,
  autoPatchelfHook,
  fetchurl,
  makeWrapper,
  curl,
  fontconfig,
  nodejs_24,
}:

let
  pname = "elyx-cli";
  version = "1.0.2";

  cliTarball = fetchurl {
    url = "https://registry.npmjs.org/@elyx-design/cli/-/cli-${version}.tgz";
    hash = "sha256-8/9RI61ZcqPlnRqCM3gqfpzIrM3yI7dtxLvGYxh56sA=";
  };

  cliNativeTarball = fetchurl {
    url = "https://registry.npmjs.org/@elyx-design/cli-linux-x64/-/cli-linux-x64-${version}.tgz";
    hash = "sha256-RHfllBbR0QrVFy2lJPNT/QbQLvV06wXUGA9R+aYPSKw=";
  };

  # @elyx-design/cli の dependencies に含まれる TypeScript 7.1.0-beta。
  # cli-linux-x64 と同様、プラットフォーム別のパッケージを手動で配置する。
  typescriptTarball = fetchurl {
    url = "https://registry.npmjs.org/typescript/-/typescript-7.1.0-beta.tgz";
    hash = "sha256-99RUVxQwRq97ox2xAP1eETqt3K519EwbuwdB5XyrNck=";
  };

  typescriptNativeTarball = fetchurl {
    url = "https://registry.npmjs.org/@typescript/typescript-linux-x64/-/typescript-linux-x64-7.1.0-beta.tgz";
    hash = "sha256-WRKGhctV9EyeZkTvXts8syFhjZVHtO6UwwOFmP/VGFU=";
  };
in
stdenv.mkDerivation {
  inherit pname version;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    curl
    fontconfig
    stdenv.cc.cc.lib
  ];

  unpackPhase = ''
    runHook preUnpack
    mkdir -p sources/cli sources/cli-native sources/typescript sources/typescript-native
    tar -xzf ${cliTarball} -C sources/cli --strip-components=1
    tar -xzf ${cliNativeTarball} -C sources/cli-native --strip-components=1
    tar -xzf ${typescriptTarball} -C sources/typescript --strip-components=1
    tar -xzf ${typescriptNativeTarball} -C sources/typescript-native --strip-components=1
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    # Node のモジュール解決が launcher と analyzer から見つけられるよう、
    # npm install -g 相当の node_modules レイアウトに並べる。
    mkdir -p $out/lib/node_modules/@elyx-design $out/lib/node_modules/@typescript
    cp -r sources/cli $out/lib/node_modules/@elyx-design/cli
    cp -r sources/cli-native $out/lib/node_modules/@elyx-design/cli-linux-x64
    cp -r sources/typescript $out/lib/node_modules/typescript
    cp -r sources/typescript-native $out/lib/node_modules/@typescript/typescript-linux-x64

    makeWrapper ${lib.getExe nodejs_24} $out/bin/elyx \
      --add-flags $out/lib/node_modules/@elyx-design/cli/dist/cli.js

    runHook postInstall
  '';

  meta = {
    description = "Command-line tools for Elyx";
    homepage = "https://elyx.design";
    downloadPage = "https://www.npmjs.com/package/@elyx-design/cli";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "elyx";
  };
}
