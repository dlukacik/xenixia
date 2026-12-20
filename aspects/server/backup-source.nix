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
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII8KtRplFU8ErBA/GYvZjWUs5qvYWWLspgvvdIkvjbQP syncoid@nixVault"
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
