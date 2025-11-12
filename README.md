# Nix Python Library Path Patching

This flake demonstrates how to patch a Python interpreter to find shared libraries (like `libz` and `libstdc++`) at runtime using `autoPatchelfHook` and `patchelf`. This solves the common problem where Python packages installed via `uv` or `pip` in a virtual environment can't find system libraries they depend on.

## The Problem

When using tools like `uv` to install packages with C extensions (like NumPy) in a Nix environment, you get errors like:
```
ImportError: ... libz.so: cannot open shared object file ...
```

This happens because the Python packages are installed outside the Nix store and don't know where to find required libraries.

## The Solution

The `package.nix` file uses `autoPatchelfHook` along with `patchelf` to modify the Python binary. This bakes library paths directly into the interpreter, making Python aware of where to find libraries without environment variable juggling.

The key steps are:

1. Copy the standard Python to a new directory
2. Use `autoPatchelfHook` and `patchelf` to add required libraries as direct dependencies:
   ```nix
   patchelf --add-needed "libz.so" "$out/bin/python3"
   patchelf --add-needed "libstdc++.so" "$out/bin/python3"
   ```

## Usage

```bash
nix develop
```

The dev shell runs a test that:
1. Tries installing NumPy with the standard Python (fails)
2. Tries installing NumPy with the patched Python (succeeds)

## Result

The patched interpreter can successfully use C extension packages installed via `uv` or `pip`:

```bash
 $ nix develop
==== TESTING PYTHON /nix/store/cfapjd2rvqrpry4grb0kljnp8bvnvfxz-python3-3.13.8/bin/python3.13 ===
ERROR
ImportError: libstdc++.so.6: cannot open shared object file: No such file or directory
Original error was: libstdc++.so.6: cannot open shared object file: No such file or directory
======
==== TESTING PYTHON /nix/store/zqiaqip603kgz90pxyk0ph6ii4yzqhgh-pythonWithLibs/bin/python3.13 ===
SUCCESS
======
```
