# Elyx デスクトップアプリ (https://elyx.design) は AppImage のみを配布している。
# appimageTools.wrapType2 で NixOS 上で動く FHS ラッパーにする。
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "elyx-desktop";
  version = "1.0.2";

  # Web サイトの latest リンクではなく、electron-updater の latest-linux.yml が
  # 指すビルド固定の AppImage を使う。更新するときは version と hash を
  # 一緒に更新する。
  src = fetchurl {
    url = "https://updates.elyx.design/public/builds/a43785e5-8d77-41e1-9b2a-882077048003/Elyx-${version}-x86_64.AppImage";
    hash = "sha256-aSWI0KGZEwfIdpOVjFLJz2x4U7dyeOVNkqskzRhXVB0=";
  };

  # wrapType2 が内部で展開するものと同じ derivation になるので、ここでは
  # desktop ファイルやアイコンの取り出し用に参照する。
  contents = appimageTools.extract {
    inherit pname version;
    inherit src;
  };
in
appimageTools.wrapType2 {
  inherit pname version;
  inherit src;

  # Electron の native-keymap ネイティブモジュールが実行時に dlopen する。
  # FHS 環境の既定セットに含まれないため明示的に同梱する。
  extraPkgs = pkgs: [ pkgs.libxkbfile ];

  # バイナリ名を elyx にすると CLI パッケージの bin/elyx と衝突するため、
  # デスクトップ版は elyx-desktop として公開する。
  extraInstallCommands = ''
    install -Dm644 ${contents}/elyx.desktop $out/share/applications/elyx.desktop
    substituteInPlace $out/share/applications/elyx.desktop \
      --replace-fail 'Exec=AppRun %U' 'Exec=${pname} %U'

    install -Dm644 ${contents}/usr/share/icons/hicolor/1024x1024/apps/elyx.png \
      $out/share/icons/hicolor/1024x1024/apps/elyx.png

    install -Dm644 ${contents}/usr/share/mime/packages/elyx.xml \
      $out/share/mime/packages/elyx.xml
  '';

  meta = {
    description = "Design tool for creating production-ready interfaces, with AI agents";
    homepage = "https://elyx.design";
    downloadPage = "https://elyx.design/#download";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
