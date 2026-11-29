# TWRP device tree for Lenovo Xiaoxin Pad Pro GT / Yoga Tab (TB710FU)

| Device | Model |
| ------ | ----- |
| TB710FU | Lenovo Xiaoxin Pad Pro GT 11.1 / Yoga Tab (topaz), Snapdragon 8 Gen 3 (SM8650) |

TWRP 3.7.1_16 (Android 16 base). Landscape theme, 3200x2000.
Vendor parts from `TB710FU_ROW_OPEN_USER_Q00019.0_A16_ZUI_17.5.04.082_ST_260817`.

## Requirements

- **The image is signed with the AOSP `testkey_rsa4096` (rollback index 1).**
  A locked bootloader boots it only when the installed `vbmeta` chains
  `recovery` to `testkey_rsa4096` (testkey-resigned firmware, e.g. LTBox).
  Do not flash it on stock firmware whose `vbmeta` is signed by Lenovo: the
  bootloader checks the recovery signature on every boot, so a recovery it
  does not trust can stop Android from booting as well.
- Locked bootloader: `fastboot flash` is refused (`Flashing is not allowed in
  Lock State`). Write `recovery_a`/`recovery_b` through EDL instead.
- The image has no kernel: the bootloader boots it with the kernel of the
  `boot` partition and the modules of `vendor_boot` of the same slot.

## Status

Tested on one TB710FU (PRC board, locked bootloader, green state) running
ZUI 17.5.04.082 ROW (LTBox testkey, slot a) and PixelOS 17 (slot b).

- [x] Boots with the bootloader locked (testkey_rsa4096, rollback index 1)
- [x] Display, touch, brightness
- [x] Battery / CPU temperature
- [x] Decryption (FBE + metadata): no lock screen and PIN (ZUI); no lock screen (PixelOS)
- [x] ADB, MTP
- [x] ADB sideload, from the GUI (Advanced > ADB Sideload) and with `adb shell twrp sideload`
- [x] Backup and restore of boot and recovery images, and of data (PixelOS, enforcing)
- [x] A/B ROM zip installation from ADB sideload (PixelOS full OTA to the other slot), then
      Advanced > Flash Current TWRP to put TWRP on the new slot's recovery
- [x] Format Data
- [x] Reboot to system, recovery and bootloader; power off (GUI and `twrp reboot`)
- [x] Clock and time zone (follows the Android time zone after decryption)
- [x] USB-OTG (FAT32 stick: plugged in while running and before boot, mount, file manager, backup)
- [ ] Other firmware versions, ROW boards, unlocked bootloaders

## Known issues

- The A/B slot switch in the reboot menu is dangerous on a device whose
  other slot was never written: factory TB710FU units leave the firmware
  partitions of slot b empty, and the device then only comes back through
  EDL. Check the other slot before switching.
- An A/B ROM zip writes the other slot including its `recovery`, so that slot
  gets the ROM's stock recovery. Before rebooting, run Advanced > Flash Current
  TWRP (it copies the running TWRP to the other slot's recovery), or turn on
  "Automatically Reflash TWRP after flashing a ROM" in the settings first.
- `recovery.fstab` mounts the logical partitions as ext4 (stock layout).

## Build it yourself

- [TWRP-Test/platform_manifest_twrp_aosp](https://github.com/TWRP-Test/platform_manifest_twrp_aosp) (`twrp-16.0`)
- TWRP itself (`bootable/recovery`) is
  [mabig9/android_bootable_recovery](https://github.com/mabig9/android_bootable_recovery),
  a copy of the
  [lenovo-sm8650 fork](https://github.com/lenovo-sm8650/android_bootable_recovery)
  `android-16.0` (landscape button layout, CPU temperature through a symlink,
  Noto Sans CJK, Korean) at commit `e233b797`, plus these fixes on the branch
  `android-16.0-TB710FU`:
  - `ors: Install a sideloaded package only once`
  - `twrpinstall: Keep SIGPIPE ignored after a sideload` (`twrp sideload`
    killed the recovery after the install)
  - `data: Follow the Android time zone after decryption` (TWRP showed the
    right time in its default US Central zone)
  - `partition: Wait for the USB switch when disabling MTP` (the GUI sideload
    sometimes never connected because adbd came back)
  - `partition: Pick up USB storage from partition uevents and at startup`,
    `partition: Mount wildcard sub-partitions with the parent's options` and
    `partition: Take a sysfs path in the twrp.flags device column` (USB OTG
    found by its sysfs path, partitioned sticks, utf8 names)
- `.repo/local_manifests/TB710FU.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="mabig9" fetch="https://github.com/mabig9" />

  <remove-project name="android_bootable_recovery" />

  <project name="android_bootable_recovery" path="bootable/recovery" remote="mabig9" revision="android-16.0-TB710FU" />
</manifest>
```

Put this tree at `device/lenovo/TB710FU`, then:

```bash
repo sync -c -j4 --no-tags --no-clone-bundle
source build/envsetup.sh
lunch twrp_TB710FU-bp2a-eng
mka recoveryimage
```

`prebuilt/kernel` is the stock 082 GKI kernel (`6.1.157-android14-11`). It is
only used for the VINTF check at build time and is not put in the image.

### Updating the stock parts

```bash
tools/extract-blobs.sh <unpacked stock vendor partition>
```

The list is `tools/recovery-blobs.txt` (`source:target` copies to another
path). The `vendor/etc/init/*.rc` files stay the recovery versions of this
tree: the stock ones start `qseecomd` and KeyMint in `on init`, and the
recovery then hangs on the boot logo.

## Credits

This tree started as a copy of
[lenovo-sm8650/android_device_lenovo_TB520FU-twrp](https://github.com/lenovo-sm8650/android_device_lenovo_TB520FU-twrp)
(Lenovo Yoga Tab Plus TB520FU) and was adapted to the TB710FU firmware.

- [TeamWin](https://github.com/TeamWin)
- [TWRP-Test](https://github.com/TWRP-Test): `twrp-16.0` manifest and sources
- [YuKongA](https://github.com/YuKongA): TWRP-Test, the recovery VINTF manifest approach
- [wnduddld0513 / lenovo-sm8650](https://github.com/lenovo-sm8650): the TB520FU tree and the TWRP fork
- [polygraphene](https://github.com/polygraphene): TB321FU device trees, which the TB520FU tree is based on
- [Noto Sans CJK](https://github.com/notofonts/noto-cjk): Chinese, Japanese and Korean font, [SIL Open Font License 1.1](https://openfontlicense.org)
