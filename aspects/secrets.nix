{inputs, ...}: {
  flake.modules.nixos.secrets = {config, lib, ...}: {
    imports = [inputs.sops-nix.nixosModules.sops];

    sops = {
      defaultSopsFile = lib.mkDefault ../secrets/secrets.yaml;
      age.keyFile = "/var/lib/sops-nix/key.txt";

      secrets = {
        "test/hello".sopsFile = ../secrets/secrets.yaml;
        git_ssh_key = {
          sopsFile = ../secrets/secrets.yaml;
          owner = "dmluk";
          group = "users";
          mode = "0400";
        };
        dmluk_password = {
          sopsFile = ../secrets/secrets.yaml;
          neededForUsers = true;
        };
      };
    };

    users.mutableUsers = false;
    users.users.dmluk.hashedPasswordFile = config.sops.secrets.dmluk_password.path;

    home-manager.users.dmluk.programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      matchBlocks."github.com" = {
        identityFile = config.sops.secrets.git_ssh_key.path;
        identitiesOnly = true;
      };
    };
  };
}
