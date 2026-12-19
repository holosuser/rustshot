{
  description = "rustshot - Wayland screenshot helper";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };

          rustshot = pkgs.rustPlatform.buildRustPackage {
            pname = "rustshot";
            version = "1.0.0";

            src = self;

            cargoLock.lockFile = ./Cargo.lock;

            nativeBuildInputs = [
              pkgs.makeWrapper
            ];

            postInstall = ''
              wrapProgram $out/bin/rustshot \
                --prefix PATH : ${
                  pkgs.lib.makeBinPath [
                    pkgs.grim
                    pkgs.slurp
                    pkgs.wl-clipboard
                  ]
                }
            '';

            meta = {
              description = "Simple Wayland screenshot helper";
              homepage = "https://github.com/holosuser/rustshot";
              license = pkgs.lib.licenses.mit;
              platforms = pkgs.lib.platforms.linux;
              mainProgram = "rustshot";
            };
          };
        in
        {
          default = rustshot;
          rustshot = rustshot;
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/rustshot";
        };
      });

      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              rustc
              cargo
              rust-analyzer
              pkg-config
              grim
              slurp
              wl-clipboard
            ];
          };
        }
      );
    };
}
