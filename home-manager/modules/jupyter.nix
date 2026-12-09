{ pkgs, config, ... }:
let
  sage = pkgs.sage;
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
}
