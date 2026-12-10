# Test software FEL from an SD card

Use the expanded Choko v13.3.0 image and a spare SD card. This test reuses the U-Boot 2021.04 FEL patch and runs independently of the v14 updater and Helper menu.

1. Extract the expanded `.img` from the [Choko v13.3.0 release](https://github.com/ChokoGroup/Choko-Hack/releases/tag/v13.3.0). From the root of this source tree, run the command below with Python 3. Substitute the name of the extracted image for `original.img`. On Windows, use `python` if that is your Python 3 command.

   ```sh
   python3 preview-fel-delta.py --disk-image "original.img" "CHA-SD-FEL-test.img"
   ```

2. Write the new image to the spare SD card and boot the CHA from it.
3. Copy [test-sd-fel.sh](test-sd-fel.sh) and [boot-media.sh](../../src/fel/boot-media.sh) to the same folder on a USB stick. From that folder on the CHA, run this check as root.

   ```sh
   sh test-sd-fel.sh
   ```

   Continue after it reports **Verified patched SD image**. The check requires both Linux and `/boot` to be mounted from the SD card and verifies the patched bootloader fingerprints. If it fails, send the message it prints.

4. Run the reboot test.

   ```sh
   sh test-sd-fel.sh --reboot
   ```

5. Connect USB EXT to the PC and check for USB device `1f3a:efe8`. Power-cycle the CHA and run `sh test-sd-fel.sh` again to confirm a normal SD boot. For the report, include the result of the first check, whether the PC detected FEL, and the result after the power cycle.
