# Lets nixVault PULL snapshots from this server
{...}: {
  flake.modules.nixos.backupSource = {
    pkgs,
    lib,
    ...
  }: let
    sendable = ["rpool/state"]; # datasets nixVault may copy
  in {
    users.groups.syncoid = {};
    users.users.syncoid = {
      isSystemUser = true;
      group = "syncoid";
      useDefaultShell = true;
      openssh.authorizedKeys.keys = [
        # public half of nixVault's syncoid key
        "ssh-ed25519 PASTE-NIXVAULT-SYNCOID-PUBLIC-KEY syncoid@nixVault"
      ];
    };

    environment.systemPackages = with pkgs; [lzop mbuffer];

    systemd.services.syncoid-allow = {
      wantedBy = ["multi-user.target"];
      after = ["zfs-import.target"];
      serviceConfig.Type = "oneshot";
      script = lib.concatMapStringsSep "\n" (ds: "${pkgs.zfs}/bin/zfs allow -u syncoid send,hold ${ds}") sendable;
    };
  };
}
