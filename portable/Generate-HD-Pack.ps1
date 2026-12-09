param(
    [Parameter(Position = 0)]
    [string]$DatPath
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$duneHd = Join-Path $root 'bin\dune-hd.exe'
$realExe = Join-Path $root 'RealESRGAN\realesrgan-ncnn-vulkan.exe'
$models = Join-Path $root 'RealESRGAN\models'
$outputDir = Join-Path $root 'output'
$outputZip = Join-Path $outputDir 'dune-hd-pack.zip'
$modelName = 'realesr-animevideov3-x4'

function Stop-WithMessage([string]$Message) {
    Write-Host "ERREUR : $Message" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path -LiteralPath $duneHd)) {
    Stop-WithMessage "dune-hd.exe introuvable : $duneHd"
}
if (-not (Test-Path -LiteralPath $realExe)) {
    Stop-WithMessage "Real-ESRGAN introuvable : $realExe"
}
if (-not (Test-Path -LiteralPath $models)) {
    Stop-WithMessage "Dossier des modeles Real-ESRGAN introuvable : $models"
}

if ([string]::IsNullOrWhiteSpace($DatPath)) {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = 'Choisir DUNE.DAT sur le CD de Dune'
    $dialog.Filter = 'Fichier DUNE.DAT (DUNE.DAT)|DUNE.DAT;dune.dat|Tous les fichiers (*.*)|*.*'
    $dialog.CheckFileExists = $true
    $dialog.Multiselect = $false
    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
        Write-Host 'Operation annulee.' -ForegroundColor Yellow
        exit 0
    }
    $DatPath = $dialog.FileName
}

if (-not (Test-Path -LiteralPath $DatPath -PathType Leaf)) {
    Stop-WithMessage "Fichier introuvable : $DatPath"
}
$DatPath = (Resolve-Path -LiteralPath $DatPath).Path

New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

# The Dune Hybrid generator substitutes {in}, {out}, and {scale} itself.
# Quotes keep the paths with spaces safe when the patched Windows build uses cmd.exe.
$commandTemplate = '"' + $realExe + '" -m "' + $models + '" -i "{in}" -o "{out}" -n ' + $modelName + ' -s {scale} -f png'

Write-Host ''
Write-Host 'DUNE HD - GENERATION DU PACK' -ForegroundColor Cyan
Write-Host "DUNE.DAT : $DatPath"
Write-Host "Sortie   : $outputZip"
Write-Host "Moteur   : Real-ESRGAN / $modelName (4x)"
Write-Host ''
Write-Host 'La premiere generation peut prendre quelques minutes.' -ForegroundColor Yellow
Write-Host 'Les images intermediaires et apercus seront conserves dans le dossier work.'
Write-Host ''

Push-Location $root
try {
    & $duneHd build `
        --dat $DatPath `
        --out $outputZip `
        --backend command `
        --command $commandTemplate `
        --model-name $modelName `
        --model-license BSD-3-Clause `
        --model-source 'https://github.com/xinntao/Real-ESRGAN' `
        --previews
    $result = $LASTEXITCODE
}
finally {
    Pop-Location
}

if ($result -ne 0) {
    Stop-WithMessage "dune-hd s'est termine avec le code $result. Le journal ci-dessus indique l'erreur."
}

Write-Host ''
Write-Host 'Termine !' -ForegroundColor Green
Write-Host "Pack HD : $outputZip"
$report = Join-Path $root 'work\report.html'
if (Test-Path -LiteralPath $report) {
    Write-Host "Rapport : $report"
    Write-Host 'Ouverture du rapport HTML...'
    Start-Process $report
}
Write-Host ''
Write-Host 'Dans Dune Hybrid : importer le ZIP dans HD art pack, puis activer HD sprites and text.' -ForegroundColor Cyan
