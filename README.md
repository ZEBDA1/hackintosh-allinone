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
- `11` to show a code summary with file counts and line totals.

The menu is grouped by workflow: setup, EFI creation, guides/folders, then settings. The header also shows the recommended path through the tool.

## Code Summary

Current project size:

- Files counted: `6`
- Total lines: `1691`
- Non-empty lines: `1363`
- Blank lines: `328`
- Script lines: `1230`
- Docs / guide lines: `457`

By file type:

- PowerShell: `1225 lines / 1 file`
- Markdown: `457 lines / 3 files`
- Batch: `5 lines / 1 file`
- Git config: `4 lines / 1 file`

Largest files:

- `Hackintosh-AllInOne.ps1`: `1225 lines`
- `guides/dualboot-macos-windows.fr.md`: `182 lines`
- `guides/dualboot-macos-windows.en.md`: `182 lines`
- `README.md`: `93 lines`
- `Start-Hackintosh-AllInOne.bat`: `5 lines`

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

Show the code summary without the menu:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Hackintosh-AllInOne.ps1 -SummaryOnly
```

Force a language from the command line:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Hackintosh-AllInOne.ps1 -Language en
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Hackintosh-AllInOne.ps1 -Language fr
```
