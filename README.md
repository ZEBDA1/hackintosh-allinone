# Hackintosh All-in-One

Windows launcher for these projects. English is the default language, and French can be selected from the menu.

- OpCore-Simplify
- USBToolBox/tool
- USBToolBox/kext
- OCAuxiliaryTools

## Usage

Double-click `Start-Hackintosh-AllInOne.bat`, then choose:

- `1` to install or update all tools.
- `2` to launch OpCore-Simplify.
- `3` to launch USBToolBox. Its working folder is `output/USBToolBox`.
- `4` to download and open the USBToolBox kext folder.
- `5` to launch OCAuxiliaryTools.
- `6` to open the macOS + Windows dual-boot guide.
- `9` to change language.
- `10` to check dependencies.

The menu is grouped by workflow: setup, EFI creation, guides/folders, then settings. The header also shows the recommended path through the tool.

## Folders

- `guides`: local guides and checklists.
- `tools/sources`: GitHub clones or source archives.
- `tools/apps`: releases ready to run.
- `tools/downloads`: downloaded archives.
- `output`: generated files and working folders.
- `config`: local preferences, including the selected language.

## Important Notes

- The script does not automatically modify your EFI.
- Always validate `config.plist` with OCAT before booting.
- After USB mapping, add `UTBMap.kext` and `USBToolBox.kext` to `EFI/OC/Kexts`, then update `config.plist`.
- If you temporarily use `UTBDefault.kext`, remove it after creating your USB map.

## Command Line

Install or update without the menu:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Hackintosh-AllInOne.ps1 -SetupOnly
```

Check dependencies without the menu:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Hackintosh-AllInOne.ps1 -CheckOnly
```

Force a language from the command line:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Hackintosh-AllInOne.ps1 -Language en
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Hackintosh-AllInOne.ps1 -Language fr
```
