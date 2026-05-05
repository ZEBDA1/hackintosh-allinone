# Guide dual-boot macOS + Windows avec OpenCore

Source principale: https://techydruid.com/macos-windows-dualboot/

Ce guide est une version reformulee et adaptee pour ce lanceur. Il sert de checklist pratique pour installer macOS a cote de Windows avec OpenCore. Ne supprime rien sans sauvegarde et verifie toujours ton EFI avant de booter.

## Avant de commencer

- Sauvegarde les fichiers importants de Windows.
- Verifie la compatibilite de ton materiel, surtout CPU, GPU, Wi-Fi, Ethernet et stockage.
- Un Hackintosh reste non officiel et peut contrevenir a la licence Apple.
- Prepare une cle USB vide de 8 Go minimum.
- Desactive BitLocker sur les partitions que tu modifies.

## 1. Verifier Python

OpenCore Simplify utilise Python pour lancer ses scripts et generer l'EFI.

Dans ce lanceur, choisis:

```text
10. Verifier les dependances
```

Si Python est absent, installe-le depuis le Microsoft Store ou depuis le site officiel Python, puis relance la verification.

## 2. Generer l'EFI avec OpCore-Simplify

Dans le menu du lanceur:

```text
1. Installer / mettre a jour tous les outils
2. Lancer OpCore-Simplify
```

Dans OpCore-Simplify:

1. Accepte la mise a jour au premier lancement si l'outil la propose.
2. Lance le scan materiel.
3. Choisis la version de macOS compatible avec ta machine.
4. Genere l'EFI.
5. Garde une copie de l'EFI genere dans un endroit facile a retrouver.

## 3. Mapper les ports USB

Dans le menu:

```text
3. Lancer USBToolBox
4. Installer / ouvrir le dossier USBToolBox.kext
```

Dans USBToolBox:

1. Lance la detection des ports.
2. Branche un peripherique USB dans chaque port physique.
3. Attends quelques secondes par port.
4. Verifie que les ports detectes sont corrects.
5. Genere le kext de mapping, souvent nomme `UTBMap.kext` ou `USBMap.kext` selon l'outil et la version.

Ajoute ensuite dans `EFI/OC/Kexts`:

- `UTBMap.kext` ou `USBMap.kext`
- `USBToolBox.kext`

## 4. Declarer les kexts dans config.plist

Dans le menu:

```text
5. Lancer OCAuxiliaryTools
```

Avec OCAT:

1. Ouvre `EFI/OC/config.plist`.
2. Va dans `Kernel > Add`.
3. Ajoute les entrees pour ton kext de mapping USB et `USBToolBox.kext`.
4. Sauvegarde.
5. Utilise la fonction de validation d'OCAT avant de fermer.

Copier un kext dans `EFI/OC/Kexts` ne suffit pas: OpenCore doit aussi le voir dans `config.plist`.

## 5. Creer la cle USB OpenCore

Avec Rufus ou un outil equivalent:

1. Selectionne la cle USB.
2. Formate en `FAT32`.
3. Utilise une table de partition `GPT`.
4. Copie le dossier `EFI` a la racine de la cle.

La structure doit ressembler a ceci:

```text
USB:\EFI
```

## 6. Ajouter l'installeur Recovery macOS

Utilise `macrecovery` depuis OpenCorePkg:

1. Telecharge OpenCorePkg.
2. Ouvre `Utilities\macrecovery`.
3. Ouvre un terminal dans ce dossier.
4. Lance la commande correspondant a ta version de macOS depuis la documentation Dortania.
5. Attends la creation du dossier `com.apple.recovery.boot`.
6. Copie ce dossier a la racine de la cle USB.

La cle doit contenir:

```text
USB:\EFI
USB:\com.apple.recovery.boot
```

## 7. Creer une partition macOS depuis Windows

Dans `Gestion des disques`:

1. Reduis la partition Windows.
2. Prevois au minimum 50 Go, idealement 100 Go ou plus.
3. Cree un nouveau volume dans l'espace non alloue.
4. Formate-le en `exFAT`.
5. Donne-lui un nom clair, par exemple `macOS`.

Le programme d'installation macOS reformatera ensuite cette partition en APFS.

## 8. Regler le BIOS / UEFI

Les noms changent selon les cartes meres, mais verifie surtout:

- `Secure Boot`: desactive.
- `Fast Boot`: desactive si present.
- `UEFI Boot`: active.
- `CSM`: desactive si possible.
- `XHCI Hand-off`: active si present.
- La cle USB OpenCore doit etre prioritaire dans l'ordre de boot.

Sauvegarde puis redemarre.

## 9. Installer macOS

Dans le menu OpenCore:

1. Choisis l'entree de l'installeur macOS.
2. Ouvre `Disk Utility`.
3. Selectionne la partition nommee `macOS`.
4. Efface-la en `APFS` avec schema `GUID Partition Map`.
5. Ferme Disk Utility.
6. Lance l'installation macOS sur cette partition.

La machine peut redemarrer plusieurs fois. A chaque redemarrage, choisis l'entree macOS ou macOS Installer dans OpenCore, pas Windows.

## 10. Copier OpenCore sur le disque interne

Une fois macOS installe:

1. Lance OCAT cote macOS ou un autre outil de montage EFI.
2. Monte l'EFI du disque interne.
3. Monte aussi l'EFI de la cle USB si besoin.
4. Copie les dossiers `BOOT` et `OC` de la cle USB vers l'EFI interne.
5. Ejecte la cle USB et teste le demarrage.

## 11. Faire demarrer OpenCore par defaut

Depuis Windows, ouvre `Invite de commandes` en administrateur, puis lance:

```cmd
bcdedit /set {bootmgr} path \efi\boot\bootx64.efi
```

Redemarre. OpenCore doit apparaitre avant Windows et te laisser choisir entre macOS et Windows.

## Checklist finale

- Windows demarre toujours.
- macOS demarre depuis OpenCore.
- Les ports USB fonctionnent dans macOS.
- `config.plist` valide sans erreur critique.
- L'EFI interne contient `BOOT` et `OC`.
- Tu as une copie de secours de l'EFI fonctionnelle.
