# the xenixia installer! run it from the NixOS ISO with: nix run github:dlukacik/xenixia#install -- <host>
{...}: {
  perSystem = {
    pkgs,
    inputs',
    ...
  }: {
    packages.install = pkgs.writeShellApplication {
      name = "install";
      runtimeInputs = [
        pkgs.git
        pkgs.jq
        pkgs.age
        pkgs.bitwarden-cli
        pkgs.nixos-install-tools
        inputs'.disko.packages.disko
      ];
      text = builtins.readFile ./install.sh;
    };
  };
}
