{
  pkgs,
  config,
  lib,
  ...
}:
let
  sage = pkgs.sage;

  # Julia カーネルは IJulia が導入済みの環境を使って起動する。
  # IJulia 本体は nix では管理せず、ユーザーの Pkg 管理
  # (~/.julia/environments/v<major>.<minor>) に任せる。
  # 事前に `julia -e 'using Pkg; Pkg.add("IJulia")'` で導入しておくこと。
  julia = pkgs.julia-bin;
  juliaVersion = lib.versions.majorMinor julia.version;
in
{
  # SageMath の Jupyter カーネルを登録する。
  # nixpkgs の sage は kernelspec を passthru で公開しているので、
  # それを ~/.local/share/jupyter/kernels に置いて JupyterLab から選べるようにする。
  home.file."${config.xdg.dataHome}/jupyter/kernels/sagemath/kernel.json".text = builtins.toJSON (
    removeAttrs sage.kernelspec [
      "logo32"
      "logo64"
    ]
  );

  home.file."${config.xdg.dataHome}/jupyter/kernels/sagemath/logo-64x64.png".source =
    sage.kernelspec.logo64;

  # Julia の Jupyter カーネルを登録する。
  # IJulia.installkernel が生成するものと同じ定義を宣言的に持つ。
  # --project=@. により、カレントディレクトリに Project.toml があれば
  # そのプロジェクトを使い、なければ既定の環境を使う。
  home.file."${config.xdg.dataHome}/jupyter/kernels/julia-${juliaVersion}/kernel.json".text =
    builtins.toJSON
      {
        argv = [
          "${julia}/bin/julia"
          "-i"
          "--color=yes"
          "--project=@."
          "-e"
          "import IJulia; IJulia.run_kernel()"
          "{connection_file}"
        ];
        display_name = "Julia ${juliaVersion}";
        language = "julia";
        interrupt_mode = "signal";
        env = { };
      };

  # JupyterLab の表示言語を日本語にする。
  # 言語パック自体は overlays/default.nix の jupyter-ja で Python 環境に同梱している
  # (拡張機能マネージャーは Nix 環境では PyPI に到達できず失敗するため使わない)。
  # 初回だけユーザー設定を作り、以後は UI (Settings → Language) での変更を尊重する。
  home.activation.jupyterLanguageJa = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.jupyter/lab/user-settings/@jupyterlab/translation-extension/plugin.jupyterlab-settings"
    if [ ! -e "$settings" ]; then
      run mkdir -p "$(dirname "$settings")"
      run ${lib.getExe pkgs.bash} -c 'printf "%s\n" "{\"locale\": \"ja_JP\"}" > "$1"' _ "$settings"
    fi
  '';
}
