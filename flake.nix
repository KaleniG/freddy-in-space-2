{
  description = "Freddy in Space 2 (2019), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        freddy-in-space-2 = pkgs.callPackage ./package.nix { };
        default = freddy-in-space-2;
      });

      overlays.default = final: _prev: {
        freddy-in-space-2 = final.callPackage ./package.nix { };
      };

      # programs.freddy-in-space-2.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./freddy-in-space-2} ${./make-zip}
          touch $out
        '';
      });
    };
}
