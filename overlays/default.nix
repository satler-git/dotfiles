{ inputs }:
{
  # paseo-dsh-direct 0.3.x は DSH 0.3.x を要求する。nixpkgs の
  # deepseek-harness はまだ 0.2.x なので、同じ Nix レシピのまま 0.3.0-rc.3 に上げる。
  # DSH 0.3 と非互換だった dsh-codex-oauth は Web profile から削除済み。
  # 上流が 0.3 系を nixpkgs に取り込んだらこの override を削除する。
  deepseek-harness =
    final: prev:
    let
      version = "0.3.0-rc.3";
      src = final.fetchFromGitHub {
        owner = "deepseek-ai";
        repo = "deepseek-harness";
        tag = "dsh-v${version}";
        hash = "sha256-7Hud9gSpRY9ntWXSTL5y56EFHj96vzFbt6nlbefXVuA=";
        leaveDotGit = true;
        postFetch = ''
          cd $out
          git rev-parse HEAD > .git-commit
          rm -rf .git
        '';
      };
    in
    {
      deepseek-harness = prev.deepseek-harness.overrideAttrs (old: {
        inherit version src;
        pnpmDeps = final.fetchPnpmDeps {
          pname = "deepseek-harness";
          inherit version src;
          pnpm = final.pnpm_11;
          fetcherVersion = 4;
          hash = "sha256-oevol6kvPwPsUuzVAzCaDhCf92OFB+hgJVa/0a/0GBg=";
        };
        # nixpkgs の expose-internals-profile-resolution.patch は 0.3 でも適用できる。
        patches = old.patches;
      });
    };

  # npm の paseo-dsh-direct@0.3.2 と同じコミットを固定する。
  # npm の attestation (SLSA provenance) が指す gitHead と一致。
  # 権限プリセットとプランモードは DSH のアクティブなターン中でも切り替えられる。
  # 0.3.2 は設定変更全般を idle に限定していたので、上流修正までのパッチを当てる。
  # 埋め込み bridge (generated-bridge.ts) もサービス側と一緒に生成済み。
  paseo-dsh-direct = final: prev: {
    paseo-dsh-direct = final.applyPatches {
      name = "paseo-dsh-direct-0.3.2-permission-mid-turn";
      src = prev.fetchFromGitHub {
        owner = "Jecvay";
        repo = "paseo-dsh-direct";
        rev = "6271eb0384c06da2e6addd77c954623e3eacb8d3";
        hash = "sha256-G5YNQuI4WsVdcM8hsyNwrEdmWzkD8L4HVhEHx3l5s3c=";
      };
      patches = [
        ./patches/paseo-dsh-direct-0.3.2-permission-mid-turn.patch
      ];
    };
  };

  stable =
    final: _:
    let
      stablePkgs = import inputs.nixpkgs-stable {
        config = {
          allowUnfree = true;
        };
        system = final.stdenv.hostPlatform.system;
      };
    in
    {
      inherit (stablePkgs)
        audacity

        blender
        epson-escpr
        epson-escpr2
        gutenprint
        kicad

        open-webui
        reversal-icon-theme

        biome

        kalker

        pympress

        # deno # 2.3.5 crashes, denops

        gimp

        prismlauncher
        ;

      # Pin neovim to stable. Provide the *unwrapped* build as `neovim`
      # (mirroring neovim-nightly-overlay's convention) so that home-manager's
      # wrapNeovimUnstable — which expects an unwrapped neovim with a `.lua`
      # passthru — wraps the stable neovim-unwrapped instead of the nightly one.
      neovim = stablePkgs.neovim-unwrapped;
    };

  mozc-build = final: prev: {
    mozc = prev.mozc.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        for ui in src/gui/dictionary_tool/dictionary_tool.ui \
                  gui/dictionary_tool/dictionary_tool.ui; do
          if [ -f "$ui" ]; then
            substituteInPlace "$ui" \
              --replace '::mozc::gui::DictionaryContentTableWidget' \
                        'mozc::gui::DictionaryContentTableWidget'
          fi
        done
      '';
    });
  };

  # 1Password 8.12.x の MFA ダイアログは、方式の一覧から「先頭」を無条件に初期選択し、
  # 選ばれた WebAuthn (セキュリティキー) ビューが失敗すると onCancel でダイアログごと
  # 閉じてしまう。TOTP を併用登録していても、セキュリティキーがあると TOTP を選ぶ前に
  # MFA が即座に消える (上流でも known issue として認識済み; Linux では ~40ms で失敗)。
  # ユーザーが方式を明示選択していない場合に TOTP/Code を優先させる暫定パッチ。
  # 上流で修正されたらこの overlay ごと削除する。
  # 参考: overlays/1password-mfa-totp.py (app.asar を再構築して integrity も再計算)
  onepassword-mfa-totp = final: prev: {
    _1password-gui = prev._1password-gui.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.python3 ];
      postInstall = (old.postInstall or "") + ''
        python3 ${./1password-mfa-totp.py} "$out/share/1password/resources/app.asar"
      '';
    });
  };

  # JupyterLab の UI を日本語化するための言語パック。
  # nixpkgs には未収録なので PyPI の wheel から構築し、Jupyter の Python 環境に同梱する。
  # 言語パックは jupyterlab.languagepack エントリポイント経由で JupyterLab に認識されるため、
  # JUPYTER_PATH ではなく Python 環境 (buildEnv の extraLibs) に入れる必要がある。
  # 本体は jupyter の定義 (pkgs/applications/editors/jupyter/default.nix) と同じ構成。
  jupyter-ja = final: prev: {
    jupyter =
      (prev.python3.buildEnv.override {
        extraLibs = [
          prev.python3Packages.notebook
          (prev.python3Packages.buildPythonPackage rec {
            pname = "jupyterlab-language-pack-ja-JP";
            version = "4.5.post3";
            format = "wheel";
            src = final.fetchurl {
              url = "https://files.pythonhosted.org/packages/43/c0/2fc053dc32469bb1b7aadeca9dd311911abb240ebf2506e51d18de257d6b/jupyterlab_language_pack_ja_jp-4.5.post3-py2.py3-none-any.whl";
              hash = "sha256-8/6dkij3n6WyibsnFWThBrdcIb5554dKZYrSqlCQEpk=";
            };
            doCheck = false;
          })
        ];
        makeWrapperArgs = [ "--prefix JUPYTER_PATH : ${prev.jupyter-kernel.create { }}/kernels" ];
      }).overrideAttrs
        (_: {
          pname = "jupyter";
          inherit (prev.python3Packages.notebook) version;
          meta = prev.python3Packages.notebook.meta // {
            mainProgram = "jupyter";
          };
        });
  };

  pyrate-limiter = final: prev: {
    python3 = prev.python3.override {
      packageOverrides = pyfinal: pyprev: {
        "pyrate-limiter" = pyprev."pyrate-limiter".overridePythonAttrs (_: {
          doCheck = false;
        });
      };
    };
  };

  # mold = final: prev: {
  #   neovim = prev.neovim.override ({
  #     stdenv = final.useMoldLinker final.clangStdenv;
  #   });
  # };
}
