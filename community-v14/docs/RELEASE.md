# Build CHA Community Update v14.1.3

Use the extracted upstream Choko v13.3.0 full pack, the CHA-compatible ARM outputs from tools/build-native.sh, and the XInput files from tools/build-xinput.sh. Build optional maintenance files with tools/build-storage.py and supply the factory-tool directory for the compact three-file factory installer.

```sh
python3 tools/build-v14.py \
  --upstream /path/to/Choko-Hack-v13.3.0-Full-Pack \
  --native build --xinput build/xinput-root \
  --storage build/storage --factory-tools build/factory-tools \
  build/CHA-Community-Update-v14.1.3.zip
```

Run the shell suites in tests and test the full installer on supported hardware. The release ZIP includes separate factory and USB paths, checksums are published alongside it, and users provide their own game files. See THIRD-PARTY.md for source and redistribution notices.

## Prepare an SD image for FEL validation

Run `python3 preview-fel-delta.py --disk-image original.img candidate.img` on a private copy of the actual SD image. The tool writes a new image using the same verified 8 KiB SPL layouts as the installer. Keep the original image. An image with a different SPL offset or fingerprint needs a separately reviewed patch.

Follow the [SD FEL hardware test](../usb-check/sd-fel/README.md) to verify the running SD installation, request a warm FEL restart, confirm USB detection, and check normal boot after a power cycle. The release build keeps software FEL disabled when booted from SD until hardware validation passes.
