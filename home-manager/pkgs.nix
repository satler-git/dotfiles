{
  pkgs,
  lib,
  inputs,
  ...
}:
with pkgs;
[
  _1password-gui
  # _1password-cli は programs._1password がシステム側で入れる
  # (setgid ラッパー経由でないと GUI 連携が動かないため)

  ac-library
  audacity
  # aider-chat-full
  # android-studio
  aria2
  # audio-sharing

  # blender
  bottom
  brightnessctl

  # calibre
  # charm-freeze
  # claude-code
  # code-cursor
  chatgpt
  clang-tools # clangd, clang-format, clang-tidy
  codex

  d2
  deepseek-harness
  deno
  delta
  duckdb
  duf
  dust

  elan
  (callPackage ./pkgs/elyx-cli.nix { })
  (callPackage ./pkgs/elyx-desktop.nix { })
  evcxr

  f2
  fd
  ffmpeg_7-full
  fzf

  gamescope

  julia-bin

  # gg-jj
  gh
  ghq
  gimp
  gnumake
  gnutar
  go-task
  ghostscript
  graalvmPackages.graalvm-ce
  gst_all_1.gst-plugins-bad
  gst_all_1.gst-plugins-base
  gst_all_1.gst-plugins-ugly
  gst_all_1.gstreamer

  imagemagick
  # imhex
  inkscape

  jq
  jupyter

  # kicad
  # koreader
  krita

  libreoffice
  lutris

  # mindustry-wayland
  maxima
  moonlight-qt
  # mo-viewer
  mpv

  nix-init
  nix-output-monitor
  nix-update
  nix-your-shell
  nixfmt
  # nomacs
  numbat

  # onlyoffice-desktopeditors
  opam
  (callPackage ./pkgs/open-pencil.nix { })

  p7zip
  pandoc
  (inputs.paseo.packages.${pkgs.stdenv.hostPlatform.system}.desktop)
  playerctl
  podman-compose
  # prismlauncher
  pympress
  (callPackage ./pkgs/rustxng.nix { })

  sage
  scribus
  # shotcut
  smartmontools
  spotify
  sops

  # takusu-desktop
  # teip
  # todoist
  # todoist-electron
  # takusu-cli
  tirith
  trash-cli
  tre-command
  tutanota-desktop
  typos
  typst
  typst-live

  ueberzugpp
  unzip
  vesktop

  # osu-lazer-bin
  rdfind
  ripgrep
  ripgrep-all
  # rquickshare
  # rustdesk-flutter

  herdr
  hledger
  hyperfine

  vlc

  # wireshark
  wakatime-cli
  watchman
  wget
  wxmaxima

  xh

  yazi

  zip
  # zoom-us
  zotero
  zoxide
]
++ ((import ./pkgs/chromium.nix) { inherit pkgs lib; })
