{...}: {
  flake.modules.nixos.creative = {
    pkgs,
    lib,
    ...
  }: {
    services.flatpak = {
      remotes = lib.mkOptionDefault [
        {
          name = "artcraft";
          location = "https://getartcraft.com/artcraft-oci.flatpakrepo";
        }
      ];
      packages = [
        {
          appId = "ai.storyteller.artcraft-launcher";
          origin = "artcraft";
        }
        rec {
          appId = "io.github.noahhaasis.negs";
          sha256 = "fafef51575952ce9081457612b9a4baa46892919200c1a5074eb249ccd0e7af5";
          bundle = "${pkgs.fetchurl {
            url = "https://github.com/noahhaasis/negs/releases/download/v0.21.0/negs-0.21.0-linux-x86_64.flatpak";
            inherit sha256;
          }}";
        }
      ];
    };
  };
}
