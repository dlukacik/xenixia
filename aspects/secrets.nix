{ inputs, ... }: {
    flake.modules.nixos.secrets = { config, ... }: {
        imports = [ inputs.sops-nix.nixosModules.sops ];

        sops = {
            defaultSopsFile = ../secrets/secrets.yaml;
            age.keyFile = "/var/lib/sops-nix/key.txt";

            secrets = {
                "test/hello" = { };
                git_ssh_key = {
                owner = "dmluk";
                group = "users";
                mode = "0400";
            };
            dmluk_password.neededForUsers = true;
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
