{
  # from pkgs
  autoPatchelfHook,
  lib,
  libz,
  patchelf,
  stdenv,
  # expected args
  basePython,
  ...
}:
stdenv.mkDerivation {
  name = "pythonWithLibs";
  src = basePython;

  nativeBuildInputs = [
    autoPatchelfHook
    patchelf
  ];

  buildInputs = [
    stdenv.cc.cc
    libz
  ];

  buildPhase = ''
    mkdir $out
    cp -rT ${basePython} $out
    chmod -R +w $out/bin
  '';

  installPhase = let
    pythonBin = builtins.baseNameOf (lib.getExe basePython);
  in ''
    # Add desired runtime libraries with patchelf
    patchelf --add-needed "libz.so" "$out/bin/${pythonBin}"
    patchelf --add-needed "libstdc++.so" "$out/bin/${pythonBin}"
  '';
  meta = basePython.meta;
}
