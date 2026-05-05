# macOS + Windows Dual-Boot Guide with OpenCore

Main source: https://techydruid.com/macos-windows-dualboot/

This guide is a rewritten checklist adapted for this launcher. It walks through installing macOS next to Windows with OpenCore. Do not delete or resize anything important without a backup, and always validate your EFI before booting from it.

## Before You Start

- Back up important Windows files.
- Check hardware compatibility, especially CPU, GPU, Wi-Fi, Ethernet, and storage.
- A Hackintosh is unofficial and may conflict with Apple's license terms.
- Prepare an empty USB drive, 8 GB minimum.
- Disable BitLocker on any Windows partition you plan to resize or modify.

## 1. Check Python

OpenCore Simplify uses Python to run its scripts and generate the EFI.

In this launcher, choose:

```text
10. Check dependencies
```

If Python is missing, install it from the Microsoft Store or from the official Python website, then run the check again.

## 2. Generate the EFI with OpCore-Simplify

From the launcher menu:

```text
1. Install / update all tools
2. Launch OpCore-Simplify
```

Inside OpCore-Simplify:

1. Accept the first-run update if the tool offers one.
2. Run the hardware scan.
3. Choose a macOS version compatible with your machine.
4. Generate the EFI.
5. Keep a backup copy of the generated EFI.

## 3. Map USB Ports

From the launcher menu:

```text
3. Launch USBToolBox
4. Install / open USBToolBox.kext folder
```

Inside USBToolBox:

1. Start port discovery.
2. Plug a USB device into every physical USB port.
3. Wait a few seconds on each port.
4. Check that the detected ports match the real ports on your machine.
5. Generate the mapping kext, often named `UTBMap.kext` or `USBMap.kext` depending on the tool/version.

Then add these to `EFI/OC/Kexts`:

- `UTBMap.kext` or `USBMap.kext`
- `USBToolBox.kext`

## 4. Add Kexts to config.plist

From the launcher menu:

```text
5. Launch OCAuxiliaryTools
```

In OCAT:

1. Open `EFI/OC/config.plist`.
2. Go to `Kernel > Add`.
3. Add entries for your USB mapping kext and `USBToolBox.kext`.
4. Save the file.
5. Use OCAT validation before closing.

Copying a kext into `EFI/OC/Kexts` is not enough. OpenCore also needs the matching entry in `config.plist`.

## 5. Create the OpenCore USB Drive

With Rufus or an equivalent tool:

1. Select the USB drive.
2. Format it as `FAT32`.
3. Use a `GPT` partition table.
4. Copy the `EFI` folder to the root of the USB drive.

The structure should look like this:

```text
USB:\EFI
```

## 6. Add the macOS Recovery Installer

Use `macrecovery` from OpenCorePkg:

1. Download OpenCorePkg.
2. Open `Utilities\macrecovery`.
3. Open a terminal in that folder.
4. Run the command for your target macOS version from the Dortania documentation.
5. Wait for the `com.apple.recovery.boot` folder to be created.
6. Copy that folder to the root of the USB drive.

The USB drive should contain:

```text
USB:\EFI
USB:\com.apple.recovery.boot
```

## 7. Create a macOS Partition from Windows

In `Disk Management`:

1. Shrink the Windows partition.
2. Reserve at least 50 GB, ideally 100 GB or more.
3. Create a new volume from the unallocated space.
4. Format it as `exFAT`.
5. Give it a clear name, for example `macOS`.

The macOS installer will reformat this partition as APFS later.

## 8. Configure BIOS / UEFI

Names vary by motherboard, but check these settings:

- `Secure Boot`: disabled.
- `Fast Boot`: disabled if present.
- `UEFI Boot`: enabled.
- `CSM`: disabled if possible.
- `XHCI Hand-off`: enabled if present.
- The OpenCore USB drive should be first in the boot order.

Save and reboot.

## 9. Install macOS

In the OpenCore picker:

1. Choose the macOS installer entry.
2. Open `Disk Utility`.
3. Select the partition named `macOS`.
4. Erase it as `APFS` with `GUID Partition Map`.
5. Close Disk Utility.
6. Start the macOS installation on that partition.

The machine may reboot several times. After each reboot, choose the macOS or macOS Installer entry in OpenCore, not Windows.

## 10. Copy OpenCore to the Internal Disk

Once macOS is installed:

1. Launch OCAT on macOS or use another EFI mounting tool.
2. Mount the internal disk EFI partition.
3. Mount the USB drive EFI partition if needed.
4. Copy the `BOOT` and `OC` folders from the USB EFI to the internal EFI.
5. Eject the USB drive and test booting without it.

## 11. Make OpenCore the Default Boot Manager

From Windows, open `Command Prompt` as administrator, then run:

```cmd
bcdedit /set {bootmgr} path \efi\boot\bootx64.efi
```

Reboot. OpenCore should appear before Windows and let you choose between macOS and Windows.

## Final Checklist

- Windows still boots.
- macOS boots from OpenCore.
- USB ports work in macOS.
- `config.plist` validates without critical errors.
- The internal EFI contains `BOOT` and `OC`.
- You have a backup of the working EFI.
