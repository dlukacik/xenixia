{...}: {
  flake.modules.nixos.virtualization = {...}: {
    virtualisation.libvirtd.enable = true;

    programs.virt-manager.enable = true;

    users.users.dmluk.extraGroups = ["libvirtd"];

    # Optional, but makes virt-manager connect to the system VM service automatically
    home-manager.users.dmluk.dconf.settings = {
      "org/virt-manager/virt-manager/connections" = {
        autoconnect = ["qemu:///system"];
        uris = ["qemu:///system"];
      };
    };
  };
}
