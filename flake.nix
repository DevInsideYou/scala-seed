{
  description = "A flake for getting started with Scala.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
    nixpkgsForGraal21.url = "github:nixos/nixpkgs?rev=1939434b4ae04cb855edec936573c778a9ddeab0";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgsForGraal21,
      flake-utils,
    }:
    let
      supportedSystems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    flake-utils.lib.eachSystem supportedSystems (
      system:
      let
        pkgs = import ./pkgs.nix nixpkgs nixpkgsForGraal21 system;

        makeShell =
          p:
          let
            scala =
              with p;
              [
                ammonite
                coursier
                giter8
                jdk
                metals
                mill
                sbt
                scala-cli
                scalafmt
              ]
              # bloop has no aarch64-linux build upstream
              ++ lib.optional bloop.meta.available bloop;
            scalaJS = with p; [
              nodejs-preferred
            ];
            scalaNative = with p; [
              boehmgc
              clang
              libunwind
              zlib
            ];
          in
          p.mkShell {
            buildInputs = scala ++ scalaJS ++ scalaNative;
          };
      in
      {
        devShells = {
          default = makeShell pkgs.default;
          java25 = makeShell pkgs.pkgs25;
          java21 = makeShell pkgs.pkgs21;
          java17 = makeShell pkgs.pkgs17;
          java11 = makeShell pkgs.pkgs11;
          java8 = makeShell pkgs.pkgs8;
        };

        apps.default = {
          type = "app";
          program = toString (
            pkgs.default.writeShellScript "g8-wrapper" ''
              if [ $# -eq 0 ]; then
                exec ${pkgs.default.giter8}/bin/g8 devinsideyou/scala3-seed.g8
              else
                exec ${pkgs.default.giter8}/bin/g8 "$@"
              fi
            ''
          );
        };

        formatter = pkgs.default.nixfmt-tree;
      }
    );
}
