# Vérifie que chaque texte du mod existe dans toutes les langues du jeu. Code de sortie 1 au moindre manque.
# Lit les fichiers *Textes.script : chaque fonction qui teste « code == » doit renvoyer un texte pour chaque langue
# ci-dessous, puis se terminer par le texte anglais, qui sert aussi de secours.
param([string]$Dossier = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
$langues = 'fr', 'de', 'es-es', 'es-mx', 'it', 'pt', 'pl', 'ru', 'ua', 'cs', 'hu', 'tr', 'ar', 'ja', 'ko', 'zh-cn', 'zh-tw', 'th'

$racine = Join-Path $Dossier 'r6/scripts'
$scripts = @()
if (Test-Path -LiteralPath $racine) { $scripts = @(Get-ChildItem -LiteralPath $racine -Recurse -File -Filter '*.script') }
if ($scripts.Count -eq 0) {
    Write-Host 'Aucun script dans ce dépôt : rien à vérifier.'
    exit 0
}

$erreurs = New-Object System.Collections.Generic.List[string]
$nombre = 0
$fichiers = @($scripts | Where-Object { $_.Name -like '*Textes.script' })
if ($fichiers.Count -eq 0) { $erreurs.Add('Aucun fichier *Textes.script : les textes du mod doivent y être réunis.') }
foreach ($fichier in $fichiers) {
    $contenu = [IO.File]::ReadAllText($fichier.FullName)
    # Le découpage donne : début, nom de fonction, corps, nom de fonction, corps...
    $morceaux = [regex]::Split($contenu, '\bfunction\s+(\w+)\s*\(')
    for ($i = 1; $i -lt $morceaux.Count; $i += 2) {
        $nom = "$($fichier.Name), $($morceaux[$i])"
        $corps = $morceaux[$i + 1]
        if ($corps -notmatch '\bcode\s*==\s*"') { continue }
        $nombre++
        $textes = @{}
        foreach ($ligne in [regex]::Matches($corps, 'if\(\s*code\s*==\s*"([^"]*)"\s*\)\s*\{\s*return\s+"((?:[^"\\]|\\.)*)"\s*;\s*\}')) {
            $langue = $ligne.Groups[1].Value
            if ($langue -notin $langues) { $erreurs.Add("$nom : langue inconnue « $langue »") }
            if ($textes.ContainsKey($langue)) { $erreurs.Add("$nom : « $langue » en double") }
            $textes[$langue] = $ligne.Groups[2].Value
        }
        $secours = [regex]::Match($corps, '(?m)^\s*return\s+"((?:[^"\\]|\\.)*)"\s*;')
        if ($secours.Success) { $textes['en'] = $secours.Groups[1].Value }
        foreach ($langue in @('en') + $langues) {
            if (-not $textes.ContainsKey($langue)) { $erreurs.Add("$nom : « $langue » manque") }
            elseif ([string]::IsNullOrWhiteSpace($textes[$langue])) { $erreurs.Add("$nom : « $langue » est vide") }
            elseif ($textes[$langue] -match '[|;]|\\n') { $erreurs.Add("$nom : « $langue » contient un séparateur du format d'échange") }
        }
    }
}
if ($fichiers.Count -gt 0 -and $nombre -eq 0) { $erreurs.Add('Aucun texte trouvé dans les fichiers *Textes.script.') }

if ($erreurs.Count -gt 0) {
    $erreurs | ForEach-Object { Write-Host "ERREUR $_" }
    Write-Host "$($erreurs.Count) erreur(s)."
    exit 1
}
Write-Host "$nombre texte(s) présent(s) dans les $($langues.Count + 1) langues."
exit 0
