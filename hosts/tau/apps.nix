{ lib, ... }:
{
  imports = [
    # keep-sorted start
    # ../modules/apps/dropbox.nix
    ../modules/apps/battery-warn.nix
    ../modules/apps/beszel-agent.nix
    ../modules/apps/dms-shell.nix
    ../modules/apps/mosh.nix
    ../modules/apps/nixos-containers.nix
    ../modules/apps/openssh.nix
    ../modules/apps/podman.nix
    ../modules/apps/tailscale.nix
    # keep-sorted end
  ];

  my.openFirewall = false;

  # my.services.dropbox.enable = true;

  my.services.batteryWarn.enable = true;

  services.tailscale = {
    useRoutingFeatures = "both";
    # mosh は通常の SSH でネゴシエーションするため Tailscale SSH を無効化
    extraUpFlags = lib.mkForce [ ];
  };

  programs = {
    # keep-sorted start
    firefox.enable = true;
    # hyprland.enable = true;
    localsend.enable = true;
    niri.enable = true;
    steam.enable = true;
    # keep-sorted end
  };

  networking = {
    nftables.enable = true;
    firewall = {
      allowedTCPPorts = [ 3939 ];
      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPorts = [ 3939 ];
      allowedUDPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
    };
  };
}
