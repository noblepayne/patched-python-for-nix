{
  description = "A flake for ErsatzTV: Stream custom live channels using your own media.";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    supportedSystems = ["x86_64-linux" "aarch64-linux"];
    pkgsBySystem = nixpkgs.lib.getAttrs supportedSystems nixpkgs.legacyPackages;
    forAllPkgs = fn: nixpkgs.lib.mapAttrs (_: pkgs: (fn pkgs)) pkgsBySystem;
  in {
    formatter = forAllPkgs (pkgs: pkgs.alejandra);
    packages = forAllPkgs (pkgs: {
      pythonWithLibs = pkgs.callPackage ./package.nix {basePython = pkgs.python3;};
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.pythonWithLibs;
    });
    devShells = forAllPkgs (pkgs: let
      system = pkgs.stdenv.hostPlatform.system;
      inherit (self.packages.${system}) pythonWithLibs;
      pythonBin = pkgs.lib.getExe pkgs.python3;
      pythonBinWithLibs = pkgs.lib.getExe pythonWithLibs;
    in {
      default = pkgs.mkShell {
        buildInputs = [
          pkgs.uv
        ];
        shellHook = ''
          for testPython in "${pythonBin}" "${pythonBinWithLibs}"; do
                  echo "==== TESTING PYTHON $testPython ==="
                  export UV_PYTHON="$testPython"
                  export UV_NO_MANAGED_PYTHON=1
                  export UV_PYTHON_DOWNLOADS=never
                  mkdir ./testdir
                  pushd ./testdir &>/dev/null || exit
                  uv init --bare &>/dev/null
                  uv add numpy &>/dev/null
                  output=$(eval "uv run python -c 'import numpy'" 2>&1)
                  exitcode=$?
                  if [ $exitcode -eq 0 ]; then
                          echo "SUCCESS"
                          #echo "$output"
                  else
                          echo "ERROR"
                          echo "$output" | grep 'shared object'
                  fi
                  popd &>/dev/null || exit
                  rm -r ./testdir
                  echo "======"
          done
          exit
        '';
      };
    });
  };
}
