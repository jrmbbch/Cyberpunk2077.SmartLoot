# Crée l'archive du mod destinée à mod.io, à partir des seuls fichiers du dépôt.
# La version est la plus récente du CHANGELOG. Ordre, dates et fins de ligne sont fixes : une même version du dépôt
# redonne la même archive.
param([string]$Sortie = "$PSScriptRoot\..\dist")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$racine = (Resolve-Path "$PSScriptRoot\..").Path
$nom = (Get-Content "$racine\about.json" -Raw | ConvertFrom-Json).ModInfo.ModName
$version = [regex]::Match([IO.File]::ReadAllText("$racine\CHANGELOG.md"), '(?m)^## (\d+\.\d+\S*) \(').Groups[1].Value
if (-not $version) { throw 'Aucune version dans CHANGELOG.md.' }
$Sortie = (New-Item -ItemType Directory -Force $Sortie).FullName
$chemin = Join-Path $Sortie "$nom-$version.zip"
if (Test-Path $chemin) { Remove-Item $chemin }
$scripts = [string[]](Get-ChildItem "$racine\r6\scripts" -Filter *.script | ForEach-Object { "r6/scripts/$($_.Name)" })
[Array]::Sort($scripts, [StringComparer]::Ordinal)
$archive = [IO.Compression.ZipFile]::Open($chemin, 'Create')
try {
    foreach ($fichier in @('about.json') + $scripts) {
        $entree = $archive.CreateEntry($fichier)
        $entree.LastWriteTime = [DateTimeOffset]::new(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
        $octets = [IO.File]::ReadAllBytes("$racine\$fichier")
        $avecBom = $octets.Length -ge 3 -and $octets[0] -eq 0xEF -and $octets[1] -eq 0xBB -and $octets[2] -eq 0xBF
        $texte = [IO.File]::ReadAllText("$racine\$fichier") -replace "`r?`n", "`r`n"
        $flux = [IO.StreamWriter]::new($entree.Open(), [Text.UTF8Encoding]::new($avecBom))
        try { $flux.Write($texte) } finally { $flux.Dispose() }
    }
}
finally { $archive.Dispose() }
Get-Item $chemin
