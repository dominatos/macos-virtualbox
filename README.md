
![macOS inside a VirtualBox window with the dock positioned on the left](https://repository-images.githubusercontent.com/156108442/c501b100-0e5a-11eb-8b49-90afd63f5d03 "macos-guest-virtualbox.sh")

## Push-button installer of macOS on VirtualBox

[`macos-guest-virtualbox.sh`](https://github.com/dominatos/macos-virtualbox/raw/refs/heads/main/macos-guest-virtualbox.sh) is a Bash script that creates a macOS virtual machine guest on VirtualBox with unmodified macOS installation files downloaded directly from Apple servers.

A default install only requires the user to sit patiently and, less than ten times, press enter when prompted by the script, without interacting with the virtual machine.

Tested on `bash` on Ubuntu 24.04 and VirtualBox 7.2.6. Should work on most modern Linux distros.

macOS Catalina (10.15), Mojave (10.14), and High Sierra (10.13) currently supported.

## Origin

This repository is a fork of [myspaghetti/macos-virtualbox](https://github.com/myspaghetti/macos-virtualbox), which is now archived just with small fixes for newer version of VirtualBox.

## Documentation

Documentation can be viewed by executing the command `./macos-guest-virtualbox.sh documentation`

The majority of the script is either documentation, comments, or actionable error messages, which should make the script straightforward to inspect and understand.

## iCloud and iMessage connectivity and NVRAM

iCloud, iMessage, and other connected Apple services require a valid device name and serial number, board ID and serial number, and other genuine (or genuine-like) Apple parameters. These can be set in EFI and NVRAM by editing the script. See the [documentation command](#documentation) for further information.

## Storage size

The script by default assigns a target virtual disk storage size of 80GB, which is populated to about 25GB on the host on initial installation. After the installation is complete, the storage size may be increased. See the [documentation command](#documentation) for further information.

## Primary display resolution

The following primary display resolutions are supported by macOS on VirtualBox: `5120x2880` `2880x1800` `2560x1600` `2560x1440` `1920x1200` `1600x1200` `1680x1050` `1440x900` `1280x800` `1024x768` `640x480`. See the [documentation command](#documentation) for further information.

To change the resolution manually after the VM is created, you can use one of the following `VBoxManage` commands (assuming your VM name is "macOS"):

```bash
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "5120x2880"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "2880x1800"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "2560x1600"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "2560x1440"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "1920x1200"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "1600x1200"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "1680x1050"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "1440x900"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "1280x800"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "1024x768"
VBoxManage setextradata "macOS" "VBoxInternal2/EfiGraphicsResolution" "640x480"
```

## Scope and unsupported features

The scope of the script is completing a default macOS install process on VirtualBox on supported hardware. Further functioning order of VirtualBox or macOS is beyond the scope of this script. Some features may behave unexpectedly, such as USB device support, audio support, FileVault boot password prompt support, and other features, including critical functionality.

### CPU compatibility

The script is designed for x86 CPU Mac hardware. macOS guests on VirtualBox are generally incompatible with other CPU models. If the guest macOS boot process hangs on “LoadKernelFromStream”, “EndRandomSeed”, or "EXITBS", see the [documentation command](#documentation) regarding VirtualBox CPU profiles and [CPUID settings](https://www.virtualbox.org/manual/ch08.html#vboxmanage-modifyvm-teleport). Some CPU models released in 2020 and later may fail to start or complete the installer, and may require manually adjusting the CPUID settings.



### Updating macOS 10.15 (Catalina)

To enable the ability to update macOS 10.15 in VirtualBox, you may need to apply the following extra data configurations (assuming your VM name is "macOS"):

```bash
VBoxManage setextradata "macOS" "VBoxInternal/TM/TSCMode" "RealTSCOffset"
VBoxManage setextradata "macOS" "VBoxInternal/Devices/smc/0/Config/GetKeyFromRealSMC" 1
VBoxManage setextradata "macOS" "VBoxInternal/Devices/efi/0/Config/DmiSystemProduct" "MacBookPro14,3"
```

To make the boot persistent from the EFI Boot Maintenance Manager (no shell needed), you can register a permanent NVRAM entry directly:

1. Go to the Boot Maintenance Manager main menu.
2. Go to **Boot Options** → **Add Boot Option**.
3. It will show you the same file browser. Navigate to: `macOS` → `System` → `Library` → `CoreServices` → select `boot.efi`.
4. It will prompt you for a description. Type `macOS` (or anything) and save.
5. Back out to **Boot Manager**, and your new entry should now be selectable directly. It becomes the default and persists across reboots (you may also set the boot order in **Change Boot Order**).

### Performance and deployment

After successfully creating a working macOS virtual machine, consider importing it into more performant virtualization software, or packaging it for configuration management platforms for automated deployment. These virtualization and deployment applications require additional configuration that is beyond the scope of the script.

QEMU with KVM is capable of providing virtual machine hardware passthrough for near-native performance. QEMU supports the `VMDK` virtual disk image storage format, which can be configured to be created by the script. See the [documentation command](#documentation) for further information. QEMU and KVM require additional configuration that is beyond the scope of the script.

#### VirtualBox Native Execution Manager (NEM)

The VirtualBox Native Execution Manager (NEM) is an experimental VirtualBox feature. [VirtualBox uses NEM when access to VT-x and AMD-V is blocked by virtualization software or execution protection features such as Hyper-V, WSL2, WSLg, Windows Sandbox, memory integrity protection, Application Guard, Credential Guard, Device Guard, and other features and software.](https://docs.microsoft.com/en-us/troubleshoot/windows-client/application-management/virtualization-apps-not-work-with-hyper-v) macOS and the macOS installer have memory corruption issues under NEM virtualization. The script checks for NEM and exits with an error message if it is detected.

[VirtualBox can run on WSL2 and WSLg with some kernel module compilation](https://github.com/myspaghetti/macos-virtualbox/issues/525), though performance is extremely low. At the point that kernel module compilation is required, it may be preferable to use QEMU/KVM on WSL2 and WSLg, which is orders of magnitude faster than VirtualBox on WSL2 and WSLg. WSL2, WSLg, QEMU, and KVM require additional configuration that is beyond the scope of the script.

### Bootloaders

The macOS VirtualBox guest is loaded without extra bootloaders, but it is compatible with [OpenCore](https://github.com/acidanthera/OpenCorePkg/releases). OpenCore requires additional configuration that is beyond the scope of  the script.

### Audio

macOS may not support any built-in VirtualBox audio controllers. The bootloader [OpenCore](https://github.com/acidanthera/OpenCorePkg/releases) may be able to load open-source or built-in audio drivers in VirtualBox, providing the configuration for STAC9221 (Intel HD Audio) or SigmaTel STAC9700,83,84 (ICH AC97) is available.

### Display scaling

VirtualBox does not supply an EDID for its virtual display, and macOS does not enable display scaling (high PPI) without an EDID. The bootloader OpenCore can [inject an EDID](https://github.com/acidanthera/WhateverGreen/blob/master/Manual/FAQ.IntelHD.en.md#edid) which enables display scaling.

### FileVault

The VirtualBox EFI implementation does not properly load the FileVault full disk encryption password prompt upon boot. The bootloader [OpenCore](https://github.com/acidanthera/OpenCorePkg/releases/tag/0.6.9) is able to load the password prompt with the parameter `ProvideConsoleGop` set to `true`. See sample [config.plist](https://github.com/myspaghetti/macos-virtualbox/files/6600860/config.plist.txt)


## Cleanup

After installation, temporary files (disk images, download artifacts) can be removed:

```bash
./clean-repo.sh -n      # Dry-run: preview what would be removed
./clean-repo.sh         # Remove untracked files (keeps repo files + INSTRUCTIONS.md + prompt.txt)
./clean-repo.sh -x      # Also remove git-ignored files
./clean-repo.sh -h      # Show help
```

The cleanup script preserves: `LICENSE`, `README.md`, `macos-guest-virtualbox.sh` and `clean-repo.sh` itself.

## Dependencies

The following dependencies should be available through a package manager:  
`bash` `coreutils` `gzip` `unzip` `wget` `xxd` `dmg2img`  `virtualbox`

The following optional packages provide optical character recognition that reduces the required interaction with the script:  
`tesseract-ocr` `tesseract-ocr-eng`

Supported versions:

* [VirtualBox](https://www.virtualbox.org/wiki/Downloads) ≥ 6.1.6, including 7.x. Versions as low as 5.2 may work.
* GNU `Bash` ≥ 4.3, on Windows run through [Cygwin](https://cygwin.com/install.html) or WSL "1", see [NEM](#virtualbox-native-execution-manager-nem)
* GNU `coreutils` ≥ 8.22, GNU `gzip` ≥ 1.5, Info-ZIP `unzip` ≥ v6.0, GNU `wget` ≥ 1.14, `xxd` ≥ 1.11
* `dmg2img` ≥ 1.6.5, on Cygwin the package is not available through the package manager so the script downloads it automatically.
* `tesseract-ocr` ≥ 4
