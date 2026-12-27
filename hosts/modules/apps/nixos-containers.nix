{
  # `nixos-container` (systemd-nspawn) による一時的な NixOS コンテナを
  # コマンドラインから作成・起動できるようにする。
  # 宣言的な `containers.<name>` は使わない。
  boot.enableContainers = true;

  networking.nat = {
    enable = true;

    # コンテナのホスト側 veth は `ve-<name>`。
    # tau は networking.nftables.enable = true なので、
    # iptables の `+` ではなく nftables の `*` ワイルドカードを使う。
    internalInterfaces = [ "ve-*" ];

    # ノート PC なので Wi-Fi (wlan0) と有線 (enp2s0) を切り替えても
    # NAT が効くよう externalInterface は固定しない。
    # これにより Tailscale 経由 (tailscale0) の DNS もマスカレードされる。
  };
}
