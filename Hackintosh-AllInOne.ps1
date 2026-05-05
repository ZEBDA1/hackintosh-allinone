[CmdletBinding()]
param(
    [ValidateSet("en", "fr")]
    [string]$Language,
    [switch]$SetupOnly,
    [switch]$UpdateOnly,
    [switch]$CheckOnly,
    [switch]$SummaryOnly,
    [switch]$NoPause
)

$ErrorActionPreference = "Stop"

$script:RootDir = Split-Path -Parent $PSCommandPath
$script:ToolsDir = Join-Path $script:RootDir "tools"
$script:SourcesDir = Join-Path $script:ToolsDir "sources"
$script:AppsDir = Join-Path $script:ToolsDir "apps"
$script:DownloadsDir = Join-Path $script:ToolsDir "downloads"
$script:OutputDir = Join-Path $script:RootDir "output"
$script:TempDir = Join-Path $script:ToolsDir "tmp"
$script:GuidesDir = Join-Path $script:RootDir "guides"
$script:ConfigDir = Join-Path $script:RootDir "config"
$script:LanguageFile = Join-Path $script:ConfigDir "language.txt"
$script:RequestedLanguage = $Language
$script:Language = "en"
$script:UserAgent = "Hackintosh-AllInOne/1.0"
$script:UiWidth = 88

$script:Repositories = @(
    @{
        Name = "OpCore-Simplify"
        Owner = "lzhoang2801"
        Repo = "OpCore-Simplify"
        Url = "https://github.com/lzhoang2801/OpCore-Simplify.git"
        Path = Join-Path $script:SourcesDir "OpCore-Simplify"
    },
    @{
        Name = "USBToolBox tool"
        Owner = "USBToolBox"
        Repo = "tool"
        Url = "https://github.com/USBToolBox/tool.git"
        Path = Join-Path $script:SourcesDir "USBToolBox-tool"
    },
    @{
        Name = "USBToolBox kext"
        Owner = "USBToolBox"
        Repo = "kext"
        Url = "https://github.com/USBToolBox/kext.git"
        Path = Join-Path $script:SourcesDir "USBToolBox-kext"
    },
    @{
        Name = "OCAuxiliaryTools"
        Owner = "ic005k"
        Repo = "OCAuxiliaryTools"
        Url = "https://github.com/ic005k/OCAuxiliaryTools.git"
        Path = Join-Path $script:SourcesDir "OCAuxiliaryTools"
    }
)

$script:Translations = @{
    en = @{
        PressEnter = "Press Enter to continue"
        Download = "Downloading: {0}"
        GitFailed = "Git failed: git {0}"
        RefuseDeleteRoot = "Refusing to delete the project root folder."
        PathOutsideWorkspace = "Path outside workspace refused: {0}"
        ExistingFolderKept = "{0}: folder already exists and is not a Git repository. Keeping it."
        DeleteFolderToForce = "Delete this folder to force a fresh download: {0}"
        SourcesDownloaded = "{0}: sources downloaded."
        RepoCheck = "{0}: checking GitHub repository..."
        NoGitZip = "Git was not found. Using the GitHub ZIP for {0}."
        RepoUpdate = "{0}: updating..."
        RepoCurrent = "{0}: up to date."
        RepoClone = "{0}: cloning..."
        RepoCloned = "{0}: cloned."
        ExistingNoClone = "{0}: folder already exists but is not a Git clone."
        LatestRelease = "{0}: looking for the latest release..."
        NoCompatibleAsset = "{0}: no compatible asset found in release {1}."
        AlreadyInstalled = "{0}: already installed ({1}, {2})."
        Extracting = "{0}: extracting..."
        Installed = "{0}: installed ({1}, {2})."
        AllReady = "All tools are ready."
        UnknownRepo = "Unknown repository: {0}"
        LauncherMissing = "Launcher not found: {0}"
        OpeningOpCore = "Opening OpCore-Simplify..."
        UsbExeMissing = "USBToolBox executable not found in {0}"
        UsbAdminWarn = "USBToolBox may need administrator rights to read all hardware details."
        UsbAdminPrompt = "Launch USBToolBox as administrator? [Y/n]"
        OcatExeMissing = "OCAT executable not found in {0}"
        OpeningOcat = "Opening OCAuxiliaryTools..."
        GuideMissing = "Guide not found: {0}"
        RequirementsTitle = "Local dependency status"
        WorkspaceLabel = "Workspace: {0}"
        Missing = "missing"
        SessionAdmin = "Session: administrator"
        SessionNotAdmin = "Session: not administrator"
        ErrorPrefix = "[ERROR] {0}"
        MainTitle = "Hackintosh All-in-One"
        MainSubtitle = "EFI builder, USB mapping, OCAT, and dual-boot guide in one place."
        RecommendedFlow = "Recommended flow: 1 -> 2 -> 3 -> 4 -> 5 -> 6"
        StatusReady = "Ready"
        FolderLabel = "Folder: {0}"
        LanguageLabel = "Language: English"
        MenuSectionSetup = "SETUP"
        MenuSectionBuild = "BUILD EFI"
        MenuSectionDocs = "GUIDES & FOLDERS"
        MenuSectionSettings = "SETTINGS"
        ActionInstallTitle = "Install / update all tools"
        ActionInstallDesc = "Sync GitHub sources and download the latest releases."
        ActionOpCoreTitle = "Launch OpCore-Simplify"
        ActionOpCoreDesc = "Generate or refresh an OpenCore EFI."
        ActionUsbTitle = "Launch USBToolBox"
        ActionUsbDesc = "Map physical USB ports from Windows."
        ActionKextTitle = "Install / open USBToolBox.kext"
        ActionKextDesc = "Get the release kext used by USBToolBox maps."
        ActionOcatTitle = "Launch OCAuxiliaryTools"
        ActionOcatDesc = "Edit and validate config.plist."
        ActionGuideTitle = "Open dual-boot guide"
        ActionGuideDesc = "Checklist for macOS + Windows with OpenCore."
        ActionOutputTitle = "Open output folder"
        ActionOutputDesc = "Generated files and tool working folders."
        ActionSourcesTitle = "Open sources folder"
        ActionSourcesDesc = "Local copies of the GitHub repositories."
        ActionLanguageTitle = "Change language"
        ActionLanguageDesc = "Switch between English and French."
        ActionRequirementsTitle = "Check dependencies"
        ActionRequirementsDesc = "Show Git, Python, PowerShell, and admin status."
        ActionSummaryTitle = "Code summary"
        ActionSummaryDesc = "Count project files, script lines, docs, and totals."
        ActionExitTitle = "Exit"
        ActionExitDesc = "Close the launcher."
        CodeSummaryTitle = "Code summary"
        CodeSummaryScope = "Scope: tracked project files and non-ignored local files."
        CodeSummaryFiles = "Files counted"
        CodeSummaryTotalLines = "Total lines"
        CodeSummaryNonEmptyLines = "Non-empty lines"
        CodeSummaryBlankLines = "Blank lines"
        CodeSummaryScriptLines = "Script lines"
        CodeSummaryDocsLines = "Docs / guide lines"
        CodeSummaryByType = "Lines by file type"
        CodeSummaryLargestFiles = "Largest files"
        CodeSummaryNoFiles = "No countable files found."
        CodeSummaryLineUnit = "lines"
        CodeSummaryFileUnit = "files"
        MenuInstallAll = "1. Install / update all tools"
        MenuOpCore = "2. Launch OpCore-Simplify"
        MenuUsb = "3. Launch USBToolBox"
        MenuKext = "4. Install / open USBToolBox.kext folder"
        MenuOcat = "5. Launch OCAuxiliaryTools"
        MenuGuide = "6. Open the macOS + Windows dual-boot guide"
        MenuOutput = "7. Open output folder"
        MenuSources = "8. Open sources folder"
        MenuLanguage = "9. Change language"
        MenuRequirements = "10. Check dependencies"
        MenuExit = "0. Exit"
        ChoicePrompt = "Choice"
        InvalidChoice = "Invalid choice."
        LanguagePromptTitle = "Language selection"
        LanguagePromptHelp = "1. English (default)"
        LanguagePromptFrench = "2. French"
        LanguageChoicePrompt = "Language [1]"
        LanguageSet = "Language set to English."
    }
    fr = @{
        PressEnter = "Appuie sur Entree pour continuer"
        Download = "Telechargement: {0}"
        GitFailed = "Git a echoue: git {0}"
        RefuseDeleteRoot = "Refus de supprimer le dossier racine du projet."
        PathOutsideWorkspace = "Chemin hors workspace refuse: {0}"
        ExistingFolderKept = "{0}: dossier deja present sans depot Git. Je le conserve."
        DeleteFolderToForce = "Supprime ce dossier pour forcer un nouveau telechargement: {0}"
        SourcesDownloaded = "{0}: sources telechargees."
        RepoCheck = "{0}: verification du depot GitHub..."
        NoGitZip = "Git introuvable. Utilisation du ZIP GitHub pour {0}."
        RepoUpdate = "{0}: mise a jour..."
        RepoCurrent = "{0}: a jour."
        RepoClone = "{0}: clonage..."
        RepoCloned = "{0}: clone."
        ExistingNoClone = "{0}: dossier deja present mais ce n'est pas un clone Git."
        LatestRelease = "{0}: recherche de la derniere release..."
        NoCompatibleAsset = "{0}: aucun asset compatible trouve dans la release {1}."
        AlreadyInstalled = "{0}: deja installe ({1}, {2})."
        Extracting = "{0}: extraction..."
        Installed = "{0}: installe ({1}, {2})."
        AllReady = "Tous les outils sont prets."
        UnknownRepo = "Depot inconnu: {0}"
        LauncherMissing = "Lanceur introuvable: {0}"
        OpeningOpCore = "Ouverture de OpCore-Simplify..."
        UsbExeMissing = "Executable USBToolBox introuvable dans {0}"
        UsbAdminWarn = "USBToolBox peut avoir besoin des droits administrateur pour lire tout le materiel."
        UsbAdminPrompt = "Lancer USBToolBox en administrateur ? [O/n]"
        OcatExeMissing = "Executable OCAT introuvable dans {0}"
        OpeningOcat = "Ouverture de OCAuxiliaryTools..."
        GuideMissing = "Guide introuvable: {0}"
        RequirementsTitle = "Etat des dependances locales"
        WorkspaceLabel = "Workspace: {0}"
        Missing = "introuvable"
        SessionAdmin = "Session: administrateur"
        SessionNotAdmin = "Session: non administrateur"
        ErrorPrefix = "[ERREUR] {0}"
        MainTitle = "Hackintosh All-in-One"
        MainSubtitle = "Generation EFI, mapping USB, OCAT et guide dual-boot au meme endroit."
        RecommendedFlow = "Parcours conseille: 1 -> 2 -> 3 -> 4 -> 5 -> 6"
        StatusReady = "Pret"
        FolderLabel = "Dossier: {0}"
        LanguageLabel = "Langue: Francais"
        MenuSectionSetup = "INSTALLATION"
        MenuSectionBuild = "CREER L'EFI"
        MenuSectionDocs = "GUIDES & DOSSIERS"
        MenuSectionSettings = "REGLAGES"
        ActionInstallTitle = "Installer / mettre a jour tous les outils"
        ActionInstallDesc = "Synchronise les sources GitHub et telecharge les dernieres releases."
        ActionOpCoreTitle = "Lancer OpCore-Simplify"
        ActionOpCoreDesc = "Genere ou rafraichit une EFI OpenCore."
        ActionUsbTitle = "Lancer USBToolBox"
        ActionUsbDesc = "Mappe les ports USB physiques depuis Windows."
        ActionKextTitle = "Installer / ouvrir USBToolBox.kext"
        ActionKextDesc = "Recupere le kext release utilise par les maps USBToolBox."
        ActionOcatTitle = "Lancer OCAuxiliaryTools"
        ActionOcatDesc = "Edite et valide config.plist."
        ActionGuideTitle = "Ouvrir le guide dual-boot"
        ActionGuideDesc = "Checklist macOS + Windows avec OpenCore."
        ActionOutputTitle = "Ouvrir le dossier output"
        ActionOutputDesc = "Fichiers generes et dossiers de travail."
        ActionSourcesTitle = "Ouvrir le dossier sources"
        ActionSourcesDesc = "Copies locales des depots GitHub."
        ActionLanguageTitle = "Changer la langue"
        ActionLanguageDesc = "Basculer entre anglais et francais."
        ActionRequirementsTitle = "Verifier les dependances"
        ActionRequirementsDesc = "Affiche Git, Python, PowerShell et le statut admin."
        ActionSummaryTitle = "Resume du code"
        ActionSummaryDesc = "Compte les fichiers, lignes de script, docs et totaux."
        ActionExitTitle = "Quitter"
        ActionExitDesc = "Ferme le lanceur."
        CodeSummaryTitle = "Resume du code"
        CodeSummaryScope = "Portee: fichiers suivis par Git et fichiers locaux non ignores."
        CodeSummaryFiles = "Fichiers comptes"
        CodeSummaryTotalLines = "Lignes totales"
        CodeSummaryNonEmptyLines = "Lignes non vides"
        CodeSummaryBlankLines = "Lignes vides"
        CodeSummaryScriptLines = "Lignes de script"
        CodeSummaryDocsLines = "Lignes de docs / guides"
        CodeSummaryByType = "Lignes par type de fichier"
        CodeSummaryLargestFiles = "Plus gros fichiers"
        CodeSummaryNoFiles = "Aucun fichier comptabilisable trouve."
        CodeSummaryLineUnit = "lignes"
        CodeSummaryFileUnit = "fichiers"
        MenuInstallAll = "1. Installer / mettre a jour tous les outils"
        MenuOpCore = "2. Lancer OpCore-Simplify"
        MenuUsb = "3. Lancer USBToolBox"
        MenuKext = "4. Installer / ouvrir le dossier USBToolBox.kext"
        MenuOcat = "5. Lancer OCAuxiliaryTools"
        MenuGuide = "6. Ouvrir le guide dual-boot macOS + Windows"
        MenuOutput = "7. Ouvrir le dossier output"
        MenuSources = "8. Ouvrir le dossier sources"
        MenuLanguage = "9. Changer la langue"
        MenuRequirements = "10. Verifier les dependances"
        MenuExit = "0. Quitter"
        ChoicePrompt = "Choix"
        InvalidChoice = "Choix invalide."
        LanguagePromptTitle = "Selection de la langue"
        LanguagePromptHelp = "1. Anglais (par defaut)"
        LanguagePromptFrench = "2. Francais"
        LanguageChoicePrompt = "Langue [1]"
        LanguageSet = "Langue definie sur Francais."
    }
}

function Get-Text {
    param(
        [string]$Key,
        [Parameter(ValueFromRemainingArguments = $true)]
        [object[]]$Values
    )

    $languageTable = $script:Translations[$script:Language]
    if (-not $languageTable -or -not $languageTable.ContainsKey($Key)) {
        $languageTable = $script:Translations["en"]
    }

    $template = $languageTable[$Key]
    if ($Values -and $Values.Count -gt 0) {
        return [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, $template, $Values)
    }

    return $template
}

function Normalize-Language {
    param([string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return "en"
    }

    switch -Regex ($Value.Trim().ToLowerInvariant()) {
        "^(2|fr|french|francais)$" { return "fr" }
        default { return "en" }
    }
}

function Set-AppLanguage {
    param(
        [string]$LanguageCode,
        [switch]$Persist
    )

    $script:Language = Normalize-Language -Value $LanguageCode

    if ($Persist) {
        New-Item -ItemType Directory -Force -Path $script:ConfigDir | Out-Null

        for ($attempt = 1; $attempt -le 3; $attempt++) {
            try {
                [System.IO.File]::WriteAllText(
                    $script:LanguageFile,
                    $script:Language,
                    [System.Text.Encoding]::ASCII
                )
                return
            }
            catch {
                if ($attempt -eq 3) {
                    Write-Warn "Could not save language preference: $($_.Exception.Message)"
                    return
                }

                Start-Sleep -Milliseconds 150
            }
        }
    }
}

function Initialize-Language {
    param([string]$RequestedLanguage)

    if ($RequestedLanguage) {
        Set-AppLanguage -LanguageCode $RequestedLanguage -Persist
        return
    }

    if (Test-Path -LiteralPath $script:LanguageFile) {
        $savedLanguage = Get-Content -LiteralPath $script:LanguageFile -Raw
        Set-AppLanguage -LanguageCode $savedLanguage
        return
    }

    Set-AppLanguage -LanguageCode "en"
}

function Select-AppLanguage {
    Write-Host ""
    Write-Host (Get-Text "LanguagePromptTitle") -ForegroundColor Cyan
    Write-Host (Get-Text "LanguagePromptHelp")
    Write-Host (Get-Text "LanguagePromptFrench")
    Write-Host ""

    $choice = Read-Host (Get-Text "LanguageChoicePrompt")
    Set-AppLanguage -LanguageCode $choice -Persist
    Write-Ok (Get-Text "LanguageSet")
}

function Initialize-Workspace {
    foreach ($path in @(
        $script:ToolsDir,
        $script:SourcesDir,
        $script:AppsDir,
        $script:DownloadsDir,
        $script:OutputDir,
        $script:TempDir,
        $script:GuidesDir,
        $script:ConfigDir,
        (Join-Path $script:OutputDir "USBToolBox")
    )) {
        New-Item -ItemType Directory -Force -Path $path | Out-Null
    }
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "[OK]   $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
}

function Wait-ForUser {
    if (-not $NoPause) {
        Write-Host ""
        Read-Host (Get-Text "PressEnter") | Out-Null
    }
}

function Invoke-GitHubApi {
    param([string]$Path)

    $uri = "https://api.github.com/$Path"
    Invoke-RestMethod -Uri $uri -Headers @{ "User-Agent" = $script:UserAgent }
}

function Test-CommandExists {
    param([string]$Command)
    $null -ne (Get-Command $Command -ErrorAction SilentlyContinue)
}

function Assert-PathInsideWorkspace {
    param([string]$Path)

    $root = [System.IO.Path]::GetFullPath($script:RootDir)
    $full = [System.IO.Path]::GetFullPath($Path)

    if ($full.Equals($root, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw (Get-Text "RefuseDeleteRoot")
    }

    $rootWithSeparator = $root.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar

    if (-not $full.StartsWith($rootWithSeparator, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw (Get-Text "PathOutsideWorkspace" $full)
    }
}

function Remove-WorkspacePath {
    param([string]$Path)

    if (Test-Path -LiteralPath $Path) {
        Assert-PathInsideWorkspace -Path $Path
        Remove-Item -LiteralPath $Path -Recurse -Force
    }
}

function Get-SafeFileName {
    param([string]$Name)
    return ($Name -replace '[\\/:*?"<>|]', "_")
}

function Download-File {
    param(
        [string]$Url,
        [string]$Destination
    )

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
    Write-Info (Get-Text "Download" $Url)
    Invoke-WebRequest -Uri $Url -OutFile $Destination -Headers @{ "User-Agent" = $script:UserAgent } -UseBasicParsing
}

function Expand-ZipToDirectory {
    param(
        [string]$ZipPath,
        [string]$Destination
    )

    $tempExtract = Join-Path $script:TempDir ([guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Force -Path $tempExtract | Out-Null

    try {
        Expand-Archive -LiteralPath $ZipPath -DestinationPath $tempExtract -Force
        Remove-WorkspacePath -Path $Destination
        New-Item -ItemType Directory -Force -Path $Destination | Out-Null

        Get-ChildItem -LiteralPath $tempExtract -Force | ForEach-Object {
            Move-Item -LiteralPath $_.FullName -Destination $Destination -Force
        }
    }
    finally {
        Remove-WorkspacePath -Path $tempExtract
    }
}

function Invoke-Git {
    param([string[]]$Arguments)

    & git @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw (Get-Text "GitFailed" ($Arguments -join ' '))
    }
}

function Sync-RepositoryFromZip {
    param(
        [hashtable]$RepoInfo,
        [string]$DefaultBranch
    )

    $targetPath = $RepoInfo.Path
    $markerPath = Join-Path $targetPath ".managed-by-hackintosh-allinone"

    if ((Test-Path -LiteralPath $targetPath) -and -not (Test-Path -LiteralPath $markerPath)) {
        Write-Warn (Get-Text "ExistingFolderKept" $RepoInfo.Name)
        Write-Warn (Get-Text "DeleteFolderToForce" $targetPath)
        return
    }

    $zipName = Get-SafeFileName -Name "$($RepoInfo.Owner)-$($RepoInfo.Repo)-$DefaultBranch.zip"
    $zipPath = Join-Path $script:DownloadsDir $zipName
    $url = "https://github.com/$($RepoInfo.Owner)/$($RepoInfo.Repo)/archive/refs/heads/$DefaultBranch.zip"

    Download-File -Url $url -Destination $zipPath

    $tempExtract = Join-Path $script:TempDir ([guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Force -Path $tempExtract | Out-Null

    try {
        Expand-Archive -LiteralPath $zipPath -DestinationPath $tempExtract -Force
        $rootFolder = Get-ChildItem -LiteralPath $tempExtract -Directory | Select-Object -First 1
        if (-not $rootFolder) {
            throw "Unexpected source archive for $($RepoInfo.Name)."
        }

        Remove-WorkspacePath -Path $targetPath
        Move-Item -LiteralPath $rootFolder.FullName -Destination $targetPath -Force
        New-Item -ItemType File -Force -Path $markerPath | Out-Null
    }
    finally {
        Remove-WorkspacePath -Path $tempExtract
    }

    Write-Ok (Get-Text "SourcesDownloaded" $RepoInfo.Name)
}

function Sync-Repository {
    param([hashtable]$RepoInfo)

    Write-Info (Get-Text "RepoCheck" $RepoInfo.Name)
    $remoteInfo = Invoke-GitHubApi -Path "repos/$($RepoInfo.Owner)/$($RepoInfo.Repo)"
    $defaultBranch = $remoteInfo.default_branch

    if (-not (Test-CommandExists -Command "git")) {
        Write-Warn (Get-Text "NoGitZip" $RepoInfo.Name)
        Sync-RepositoryFromZip -RepoInfo $RepoInfo -DefaultBranch $defaultBranch
        return
    }

    if (Test-Path -LiteralPath (Join-Path $RepoInfo.Path ".git")) {
        Write-Info (Get-Text "RepoUpdate" $RepoInfo.Name)
        Invoke-Git -Arguments @("-C", $RepoInfo.Path, "fetch", "--all", "--prune")
        Invoke-Git -Arguments @("-C", $RepoInfo.Path, "checkout", $defaultBranch)
        Invoke-Git -Arguments @("-C", $RepoInfo.Path, "pull", "--ff-only")
        Write-Ok (Get-Text "RepoCurrent" $RepoInfo.Name)
        return
    }

    if (Test-Path -LiteralPath $RepoInfo.Path) {
        Write-Warn (Get-Text "ExistingNoClone" $RepoInfo.Name)
        Sync-RepositoryFromZip -RepoInfo $RepoInfo -DefaultBranch $defaultBranch
        return
    }

    Write-Info (Get-Text "RepoClone" $RepoInfo.Name)
    Invoke-Git -Arguments @("clone", "--depth", "1", "--branch", $defaultBranch, $RepoInfo.Url, $RepoInfo.Path)
    Write-Ok (Get-Text "RepoCloned" $RepoInfo.Name)
}

function Find-ReleaseAsset {
    param(
        [array]$Assets,
        [string[]]$PreferredNames = @(),
        [string[]]$LikePatterns = @(),
        [string[]]$RejectPatterns = @()
    )

    foreach ($name in $PreferredNames) {
        $asset = $Assets | Where-Object { $_.name -ieq $name } | Select-Object -First 1
        if ($asset) { return $asset }
    }

    foreach ($pattern in $LikePatterns) {
        $matches = $Assets | Where-Object { $_.name -like $pattern }
        foreach ($reject in $RejectPatterns) {
            $matches = $matches | Where-Object { $_.name -notlike $reject }
        }

        $asset = $matches | Select-Object -First 1
        if ($asset) { return $asset }
    }

    return $null
}

function Write-InstallMetadata {
    param(
        [string]$TargetDir,
        [object]$Release,
        [object]$Asset
    )

    $metadata = [ordered]@{
        repo = $Release.html_url
        tag = $Release.tag_name
        asset = $Asset.name
        installedAt = (Get-Date).ToString("s")
    }

    $metadataPath = Join-Path $TargetDir ".install.json"
    $metadata | ConvertTo-Json | Set-Content -LiteralPath $metadataPath -Encoding UTF8
}

function Test-InstallIsCurrent {
    param(
        [string]$TargetDir,
        [object]$Release,
        [object]$Asset
    )

    if (-not (Test-Path -LiteralPath $TargetDir)) {
        return $false
    }

    if (-not (Get-ChildItem -LiteralPath $TargetDir -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne ".install.json" } | Select-Object -First 1)) {
        return $false
    }

    $metadataPath = Join-Path $TargetDir ".install.json"
    if (-not (Test-Path -LiteralPath $metadataPath)) {
        return $false
    }

    try {
        $metadata = Get-Content -LiteralPath $metadataPath -Raw | ConvertFrom-Json
        return (($metadata.tag -eq $Release.tag_name) -and ($metadata.asset -eq $Asset.name))
    }
    catch {
        return $false
    }
}

function Install-ReleaseAsset {
    param(
        [string]$Owner,
        [string]$Repo,
        [string]$AppName,
        [string]$TargetDir,
        [string[]]$PreferredNames,
        [string[]]$LikePatterns,
        [string[]]$RejectPatterns = @(),
        [switch]$Force
    )

    Write-Info (Get-Text "LatestRelease" $AppName)
    $release = Invoke-GitHubApi -Path "repos/$Owner/$Repo/releases/latest"
    $asset = Find-ReleaseAsset -Assets $release.assets -PreferredNames $PreferredNames -LikePatterns $LikePatterns -RejectPatterns $RejectPatterns

    if (-not $asset) {
        throw (Get-Text "NoCompatibleAsset" $AppName $release.tag_name)
    }

    if ((-not $Force) -and (Test-InstallIsCurrent -TargetDir $TargetDir -Release $release -Asset $asset)) {
        Write-Ok (Get-Text "AlreadyInstalled" $AppName $release.tag_name $asset.name)
        return
    }

    $safeAssetName = Get-SafeFileName -Name $asset.name
    $downloadPath = Join-Path $script:DownloadsDir "$Owner-$Repo-$($release.tag_name)-$safeAssetName"
    Download-File -Url $asset.browser_download_url -Destination $downloadPath

    if ($asset.name -like "*.zip") {
        Write-Info (Get-Text "Extracting" $AppName)
        Expand-ZipToDirectory -ZipPath $downloadPath -Destination $TargetDir
    }
    else {
        Remove-WorkspacePath -Path $TargetDir
        New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
        Copy-Item -LiteralPath $downloadPath -Destination (Join-Path $TargetDir $asset.name) -Force
    }

    Write-InstallMetadata -TargetDir $TargetDir -Release $release -Asset $asset
    Write-Ok (Get-Text "Installed" $AppName $release.tag_name $asset.name)
}

function Install-USBToolBoxTool {
    Install-ReleaseAsset `
        -Owner "USBToolBox" `
        -Repo "tool" `
        -AppName "USBToolBox tool" `
        -TargetDir (Join-Path $script:AppsDir "USBToolBox-tool") `
        -PreferredNames @("Windows.exe", "Windows.zip") `
        -LikePatterns @("*Windows*.exe", "*Windows*.zip")
}

function Install-USBToolBoxKext {
    Install-ReleaseAsset `
        -Owner "USBToolBox" `
        -Repo "kext" `
        -AppName "USBToolBox kext" `
        -TargetDir (Join-Path $script:AppsDir "USBToolBox-kext") `
        -PreferredNames @() `
        -LikePatterns @("*RELEASE*.zip", "*.zip") `
        -RejectPatterns @("*DEBUG*")
}

function Install-OCAuxiliaryTools {
    Install-ReleaseAsset `
        -Owner "ic005k" `
        -Repo "OCAuxiliaryTools" `
        -AppName "OCAuxiliaryTools" `
        -TargetDir (Join-Path $script:AppsDir "OCAuxiliaryTools") `
        -PreferredNames @("OCAT-Win64.zip") `
        -LikePatterns @("*Win64*.zip", "*Windows*.zip")
}

function Install-All {
    Initialize-Workspace

    foreach ($repo in $script:Repositories) {
        Sync-Repository -RepoInfo $repo
    }

    Install-USBToolBoxTool
    Install-USBToolBoxKext
    Install-OCAuxiliaryTools

    Write-Ok (Get-Text "AllReady")
}

function Get-RepoPath {
    param([string]$Name)
    return (($script:Repositories | Where-Object { $_.Name -eq $Name } | Select-Object -First 1).Path)
}

function Ensure-RepoAvailable {
    param([string]$Name)

    $repo = $script:Repositories | Where-Object { $_.Name -eq $Name } | Select-Object -First 1
    if (-not $repo) {
        throw (Get-Text "UnknownRepo" $Name)
    }

    if (-not (Test-Path -LiteralPath $repo.Path)) {
        Sync-Repository -RepoInfo $repo
    }
}

function Find-Executable {
    param(
        [string]$Directory,
        [string[]]$Patterns
    )

    foreach ($pattern in $Patterns) {
        $match = Get-ChildItem -LiteralPath $Directory -Recurse -File -Filter $pattern -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notlike "*unins*" } |
            Select-Object -First 1

        if ($match) {
            return $match.FullName
        }
    }

    return $null
}

function Start-OpCoreSimplify {
    Initialize-Workspace
    Ensure-RepoAvailable -Name "OpCore-Simplify"

    $repoPath = Get-RepoPath -Name "OpCore-Simplify"
    $launcher = Join-Path $repoPath "OpCore-Simplify.bat"

    if (-not (Test-Path -LiteralPath $launcher)) {
        throw (Get-Text "LauncherMissing" $launcher)
    }

    Write-Info (Get-Text "OpeningOpCore")
    Start-Process -FilePath "cmd.exe" -ArgumentList @("/k", "`"$launcher`"") -WorkingDirectory $repoPath
}

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Start-USBToolBox {
    Initialize-Workspace
    $targetDir = Join-Path $script:AppsDir "USBToolBox-tool"

    if (-not (Test-Path -LiteralPath $targetDir)) {
        Install-USBToolBoxTool
    }

    $exe = Find-Executable -Directory $targetDir -Patterns @("Windows.exe", "*USBToolBox*.exe", "*.exe")
    if (-not $exe) {
        throw (Get-Text "UsbExeMissing" $targetDir)
    }

    $workingDir = Join-Path $script:OutputDir "USBToolBox"
    New-Item -ItemType Directory -Force -Path $workingDir | Out-Null

    if (-not (Test-IsAdmin)) {
        Write-Warn (Get-Text "UsbAdminWarn")
        $answer = Read-Host (Get-Text "UsbAdminPrompt")
        if ($answer -notmatch '^[nN]') {
            Start-Process -FilePath $exe -WorkingDirectory $workingDir -Verb RunAs
            return
        }
    }

    Start-Process -FilePath $exe -WorkingDirectory $workingDir
}

function Start-OCAuxiliaryTools {
    Initialize-Workspace
    $targetDir = Join-Path $script:AppsDir "OCAuxiliaryTools"

    if (-not (Test-Path -LiteralPath $targetDir)) {
        Install-OCAuxiliaryTools
    }

    $exe = Find-Executable -Directory $targetDir -Patterns @("OCAuxiliaryTools.exe", "OCAT.exe", "*OCAT*.exe", "*.exe")
    if (-not $exe) {
        throw (Get-Text "OcatExeMissing" $targetDir)
    }

    Write-Info (Get-Text "OpeningOcat")
    Start-Process -FilePath $exe -WorkingDirectory (Split-Path -Parent $exe)
}

function Open-Folder {
    param([string]$Path)

    Initialize-Workspace
    New-Item -ItemType Directory -Force -Path $Path | Out-Null
    Start-Process -FilePath "explorer.exe" -ArgumentList "`"$Path`""
}

function Get-DualBootGuidePath {
    $localizedGuide = Join-Path $script:GuidesDir "dualboot-macos-windows.$($script:Language).md"

    if (Test-Path -LiteralPath $localizedGuide) {
        return $localizedGuide
    }

    return (Join-Path $script:GuidesDir "dualboot-macos-windows.en.md")
}

function Open-Guide {
    param([string]$Path)

    Initialize-Workspace

    if (-not (Test-Path -LiteralPath $Path)) {
        throw (Get-Text "GuideMissing" $Path)
    }

    Start-Process -FilePath "notepad.exe" -ArgumentList "`"$Path`""
}

function Write-UiRule {
    param(
        [string]$Character = "=",
        [ConsoleColor]$Color = [ConsoleColor]::DarkCyan
    )

    Write-Host ($Character * $script:UiWidth) -ForegroundColor $Color
}

function Write-UiBadge {
    param(
        [string]$Text,
        [ConsoleColor]$BackgroundColor = [ConsoleColor]::DarkGreen
    )

    Write-Host -NoNewline "  "
    Write-Host -NoNewline (" {0} " -f $Text) -ForegroundColor Black -BackgroundColor $BackgroundColor
}

function Write-UiHeader {
    Clear-Host
    Write-UiRule -Color Cyan
    Write-Host ("  " + (Get-Text "MainTitle")) -ForegroundColor White
    Write-Host ("  " + (Get-Text "MainSubtitle")) -ForegroundColor DarkGray
    Write-UiRule -Character "-" -Color DarkCyan

    Write-UiBadge -Text (Get-Text "StatusReady")
    Write-Host ("  " + (Get-Text "RecommendedFlow")) -ForegroundColor Gray
    Write-Host ("  " + (Get-Text "FolderLabel" $script:RootDir)) -ForegroundColor DarkGray
    Write-Host ("  " + (Get-Text "LanguageLabel")) -ForegroundColor DarkGray
}

function Write-MenuSection {
    param([string]$Title)

    Write-Host ""
    Write-Host ("  " + $Title) -ForegroundColor Magenta
    Write-Host ("  " + ("-" * 30)) -ForegroundColor DarkGray
}

function Write-MenuItem {
    param(
        [string]$Number,
        [string]$Title,
        [string]$Description
    )

    Write-Host -NoNewline "  "
    Write-Host -NoNewline ("[{0}]" -f $Number).PadRight(7) -ForegroundColor Cyan
    Write-Host $Title -ForegroundColor White
    Write-Host ("         " + $Description) -ForegroundColor DarkGray
}

function Write-DependencyStatus {
    param(
        [string]$Command,
        [object]$CommandInfo
    )

    Write-Host -NoNewline "  "
    Write-Host -NoNewline $Command.PadRight(12) -ForegroundColor White

    if ($CommandInfo) {
        Write-Host -NoNewline "[OK]      " -ForegroundColor Green
        Write-Host $CommandInfo.Source -ForegroundColor DarkGray
    }
    else {
        Write-Host -NoNewline "[MISSING] " -ForegroundColor Yellow
        Write-Host (Get-Text "Missing") -ForegroundColor Yellow
    }
}

function Write-SummaryMetric {
    param(
        [string]$Label,
        [int]$Value,
        [ConsoleColor]$Color = [ConsoleColor]::White
    )

    Write-Host -NoNewline "  "
    Write-Host -NoNewline ($Label + ": ").PadRight(26) -ForegroundColor DarkGray
    Write-Host $Value -ForegroundColor $Color
}

function Get-CodeFileKind {
    param([string]$RelativePath)

    $name = [System.IO.Path]::GetFileName($RelativePath)
    $extension = [System.IO.Path]::GetExtension($RelativePath).ToLowerInvariant()

    switch ($extension) {
        ".ps1" { return "PowerShell" }
        ".psm1" { return "PowerShell" }
        ".bat" { return "Batch" }
        ".cmd" { return "Batch" }
        ".md" { return "Markdown" }
        ".json" { return "JSON" }
        ".yml" { return "YAML" }
        ".yaml" { return "YAML" }
        ".txt" { return "Text" }
        default {
            if ($name -eq ".gitignore") {
                return "Git config"
            }

            if ([string]::IsNullOrWhiteSpace($extension)) {
                return "Other"
            }

            return $extension.TrimStart(".").ToUpperInvariant()
        }
    }
}

function Test-CountableFile {
    param([string]$RelativePath)

    $name = [System.IO.Path]::GetFileName($RelativePath)
    $extension = [System.IO.Path]::GetExtension($RelativePath).ToLowerInvariant()
    $countableExtensions = @(".ps1", ".psm1", ".bat", ".cmd", ".md", ".json", ".yml", ".yaml", ".txt")

    return (($countableExtensions -contains $extension) -or ($name -eq ".gitignore"))
}

function Get-WorkspaceRelativePath {
    param([string]$Path)

    $root = [System.IO.Path]::GetFullPath($script:RootDir).TrimEnd(
        [System.IO.Path]::DirectorySeparatorChar,
        [System.IO.Path]::AltDirectorySeparatorChar
    ) + [System.IO.Path]::DirectorySeparatorChar

    $fullPath = [System.IO.Path]::GetFullPath($Path)
    if ($fullPath.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $fullPath.Substring($root.Length)
    }

    return $fullPath
}

function Get-ProjectSummaryFiles {
    $files = @()

    if (Test-CommandExists -Command "git") {
        try {
            $files = & git -C $script:RootDir ls-files --cached --others --exclude-standard
        }
        catch {
            $files = @()
        }
    }

    if (-not $files -or $files.Count -eq 0) {
        $excludedRoots = @(".git", "tools", "output", "config")
        $files = Get-ChildItem -LiteralPath $script:RootDir -Recurse -File -Force |
            Where-Object {
                $relative = Get-WorkspaceRelativePath -Path $_.FullName
                $top = ($relative -split '[\\/]')[0]
                $excludedRoots -notcontains $top
            } |
            ForEach-Object { Get-WorkspaceRelativePath -Path $_.FullName }
    }

    $files |
        Where-Object { Test-CountableFile -RelativePath $_ } |
        Sort-Object -Unique
}

function Get-CodeSummary {
    $summary = [ordered]@{
        Files = @()
        TotalLines = 0
        NonEmptyLines = 0
        BlankLines = 0
        ScriptLines = 0
        DocsLines = 0
    }

    foreach ($relativePath in (Get-ProjectSummaryFiles)) {
        $fullPath = Join-Path $script:RootDir $relativePath
        if (-not (Test-Path -LiteralPath $fullPath)) {
            continue
        }

        $lines = @(Get-Content -LiteralPath $fullPath -ErrorAction Stop)
        $totalLines = $lines.Count
        $nonEmptyLines = @($lines | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count
        $blankLines = $totalLines - $nonEmptyLines
        $kind = Get-CodeFileKind -RelativePath $relativePath

        $summary.Files += [pscustomobject]@{
            Path = $relativePath
            Kind = $kind
            Lines = $totalLines
            NonEmpty = $nonEmptyLines
            Blank = $blankLines
        }

        $summary.TotalLines += $totalLines
        $summary.NonEmptyLines += $nonEmptyLines
        $summary.BlankLines += $blankLines

        if ($kind -in @("PowerShell", "Batch")) {
            $summary.ScriptLines += $totalLines
        }
        elseif ($kind -in @("Markdown", "Text")) {
            $summary.DocsLines += $totalLines
        }
    }

    return $summary
}

function Show-CodeSummary {
    Initialize-Workspace
    $summary = Get-CodeSummary

    Write-Host ""
    Write-UiRule -Color Cyan
    Write-Host ("  " + (Get-Text "CodeSummaryTitle")) -ForegroundColor White
    Write-Host ("  " + (Get-Text "CodeSummaryScope")) -ForegroundColor DarkGray
    Write-UiRule -Character "-" -Color DarkCyan
    Write-Host ""

    if ($summary.Files.Count -eq 0) {
        Write-Host ("  " + (Get-Text "CodeSummaryNoFiles")) -ForegroundColor Yellow
        return
    }

    Write-SummaryMetric -Label (Get-Text "CodeSummaryFiles") -Value $summary.Files.Count -Color Cyan
    Write-SummaryMetric -Label (Get-Text "CodeSummaryTotalLines") -Value $summary.TotalLines -Color Green
    Write-SummaryMetric -Label (Get-Text "CodeSummaryNonEmptyLines") -Value $summary.NonEmptyLines -Color White
    Write-SummaryMetric -Label (Get-Text "CodeSummaryBlankLines") -Value $summary.BlankLines -Color DarkGray
    Write-SummaryMetric -Label (Get-Text "CodeSummaryScriptLines") -Value $summary.ScriptLines -Color Yellow
    Write-SummaryMetric -Label (Get-Text "CodeSummaryDocsLines") -Value $summary.DocsLines -Color Magenta

    Write-Host ""
    Write-Host ("  " + (Get-Text "CodeSummaryByType")) -ForegroundColor Magenta
    Write-Host ("  " + ("-" * 30)) -ForegroundColor DarkGray

    $summary.Files |
        Group-Object Kind |
        Sort-Object @{ Expression = { ($_.Group | Measure-Object Lines -Sum).Sum }; Descending = $true } |
        ForEach-Object {
            $lineCount = ($_.Group | Measure-Object Lines -Sum).Sum
            $fileCount = $_.Count
            Write-Host ("  {0,-14} {1,5} {2}  {3,3} {4}" -f $_.Name, $lineCount, (Get-Text "CodeSummaryLineUnit"), $fileCount, (Get-Text "CodeSummaryFileUnit")) -ForegroundColor Gray
        }

    Write-Host ""
    Write-Host ("  " + (Get-Text "CodeSummaryLargestFiles")) -ForegroundColor Magenta
    Write-Host ("  " + ("-" * 30)) -ForegroundColor DarkGray

    $summary.Files |
        Sort-Object Lines -Descending |
        Select-Object -First 5 |
        ForEach-Object {
            Write-Host ("  {0,5}  {1}" -f $_.Lines, $_.Path) -ForegroundColor Gray
        }
}

function Show-Requirements {
    Initialize-Workspace

    Write-Host ""
    Write-UiRule -Color Cyan
    Write-Host ("  " + (Get-Text "RequirementsTitle")) -ForegroundColor White
    Write-Host ("  " + (Get-Text "WorkspaceLabel" $script:RootDir)) -ForegroundColor DarkGray
    Write-UiRule -Character "-" -Color DarkCyan
    Write-Host ""

    foreach ($command in @("git", "python", "py", "powershell")) {
        $cmd = Get-Command $command -ErrorAction SilentlyContinue
        Write-DependencyStatus -Command $command -CommandInfo $cmd
    }

    Write-Host ""
    if (Test-IsAdmin) {
        Write-Host ("  " + (Get-Text "SessionAdmin")) -ForegroundColor Green
    }
    else {
        Write-Host ("  " + (Get-Text "SessionNotAdmin")) -ForegroundColor Yellow
    }
}

function Invoke-MenuAction {
    param([scriptblock]$Action)

    try {
        & $Action
    }
    catch {
        Write-Host ""
        Write-Host (Get-Text "ErrorPrefix" $_.Exception.Message) -ForegroundColor Red
    }

    Wait-ForUser
}

function Show-MainMenu {
    Initialize-Workspace

    while ($true) {
        Write-UiHeader

        Write-MenuSection -Title (Get-Text "MenuSectionSetup")
        Write-MenuItem -Number "1" -Title (Get-Text "ActionInstallTitle") -Description (Get-Text "ActionInstallDesc")

        Write-MenuSection -Title (Get-Text "MenuSectionBuild")
        Write-MenuItem -Number "2" -Title (Get-Text "ActionOpCoreTitle") -Description (Get-Text "ActionOpCoreDesc")
        Write-MenuItem -Number "3" -Title (Get-Text "ActionUsbTitle") -Description (Get-Text "ActionUsbDesc")
        Write-MenuItem -Number "4" -Title (Get-Text "ActionKextTitle") -Description (Get-Text "ActionKextDesc")
        Write-MenuItem -Number "5" -Title (Get-Text "ActionOcatTitle") -Description (Get-Text "ActionOcatDesc")

        Write-MenuSection -Title (Get-Text "MenuSectionDocs")
        Write-MenuItem -Number "6" -Title (Get-Text "ActionGuideTitle") -Description (Get-Text "ActionGuideDesc")
        Write-MenuItem -Number "7" -Title (Get-Text "ActionOutputTitle") -Description (Get-Text "ActionOutputDesc")
        Write-MenuItem -Number "8" -Title (Get-Text "ActionSourcesTitle") -Description (Get-Text "ActionSourcesDesc")

        Write-MenuSection -Title (Get-Text "MenuSectionSettings")
        Write-MenuItem -Number "9" -Title (Get-Text "ActionLanguageTitle") -Description (Get-Text "ActionLanguageDesc")
        Write-MenuItem -Number "10" -Title (Get-Text "ActionRequirementsTitle") -Description (Get-Text "ActionRequirementsDesc")
        Write-MenuItem -Number "11" -Title (Get-Text "ActionSummaryTitle") -Description (Get-Text "ActionSummaryDesc")
        Write-MenuItem -Number "0" -Title (Get-Text "ActionExitTitle") -Description (Get-Text "ActionExitDesc")
        Write-Host ""

        $choice = Read-Host (Get-Text "ChoicePrompt")

        switch ($choice) {
            "1" { Invoke-MenuAction { Install-All } }
            "2" { Invoke-MenuAction { Start-OpCoreSimplify } }
            "3" { Invoke-MenuAction { Start-USBToolBox } }
            "4" {
                Invoke-MenuAction {
                    Install-USBToolBoxKext
                    Open-Folder -Path (Join-Path $script:AppsDir "USBToolBox-kext")
                }
            }
            "5" { Invoke-MenuAction { Start-OCAuxiliaryTools } }
            "6" { Invoke-MenuAction { Open-Guide -Path (Get-DualBootGuidePath) } }
            "7" { Invoke-MenuAction { Open-Folder -Path $script:OutputDir } }
            "8" { Invoke-MenuAction { Open-Folder -Path $script:SourcesDir } }
            "9" { Invoke-MenuAction { Select-AppLanguage } }
            "10" { Invoke-MenuAction { Show-Requirements } }
            "11" { Invoke-MenuAction { Show-CodeSummary } }
            "0" { return }
            default { Invoke-MenuAction { Write-Warn (Get-Text "InvalidChoice") } }
        }
    }
}

Initialize-Workspace
Initialize-Language -RequestedLanguage $script:RequestedLanguage

if ($SetupOnly -or $UpdateOnly) {
    Install-All
    exit 0
}

if ($CheckOnly) {
    Show-Requirements
    exit 0
}

if ($SummaryOnly) {
    Show-CodeSummary
    exit 0
}

Show-MainMenu
