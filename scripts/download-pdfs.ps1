param(
    [string]$Destination = (Join-Path $HOME 'dev\cheatsheets'),
    [uri]$FeedUrl = 'https://cheatsheets.tiogars.fr/rss.xml',
    [string]$LogPath = (Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Cheatsheets\logs\download-pdfs.log')
)

$ErrorActionPreference = 'Stop'
function Write-Log([string]$Message) {
    Write-Host ('[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message)
}

# GitHub Pages redirige cet ancien domaine HTTPS vers HTTP.
function ConvertTo-CurrentSite([uri]$Url) {
    if ($Url.IsAbsoluteUri -and $Url.Scheme -eq 'https' -and
        $Url.Authority -eq 'tiogars.github.io' -and
        $Url.AbsolutePath.StartsWith('/cheatsheets/')) {
        return [uri]('https://cheatsheets.tiogars.fr/' + $Url.AbsolutePath.Substring('/cheatsheets/'.Length) + $Url.Query + $Url.Fragment)
    }
    return $Url
}

$LogPath = [IO.Path]::GetFullPath($LogPath)
$null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($LogPath))
Start-Transcript -Path $LogPath -Append | Out-Null
try {
    $FeedUrl = ConvertTo-CurrentSite $FeedUrl
    Write-Log "Début de la récupération. PowerShell : $($PSVersionTable.PSVersion). Destination : $Destination. Flux : $FeedUrl"
    if ($FeedUrl.Scheme -notin @('https', 'http')) {
        throw 'Le flux doit utiliser HTTP ou HTTPS.'
    }
    $null = [IO.Directory]::CreateDirectory($Destination)
    $Destination = (Resolve-Path -LiteralPath $Destination).Path
    $settings = New-Object System.Xml.XmlReaderSettings
    $settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
    $settings.XmlResolver = $null
    Write-Log "Lecture du flux : $FeedUrl"
    $response = Invoke-WebRequest -Uri $FeedUrl -UseBasicParsing -TimeoutSec 60
    Write-Log "Flux reçu : HTTP $($response.StatusCode)"
    $reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new([string]$response.Content), $settings)
    try {
        $feed = New-Object System.Xml.XmlDocument
        $feed.Load($reader)
    } finally {
        $reader.Dispose()
    }
    $found = 0
    $downloaded = 0
    $skipped = 0
    foreach ($item in $feed.rss.channel.item) {
        if ($item.enclosure.type -ne 'application/pdf') { continue }
        $found++
        $url = [uri]$item.enclosure.url
        if ($FeedUrl.Authority -eq 'cheatsheets.tiogars.fr') {
            $url = ConvertTo-CurrentSite $url
        }
        if (-not $url.IsAbsoluteUri) { throw "URL de PDF non autorisée : $url" }
        $name = $url.Segments[-1]
        $directory = $FeedUrl.AbsolutePath.Substring(0, $FeedUrl.AbsolutePath.LastIndexOf('/') + 1)
        if ($url.Scheme -ne $FeedUrl.Scheme -or $url.Authority -ne $FeedUrl.Authority -or
            $name -cnotmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]*\.pdf$' -or
            $url.AbsolutePath -ne ($directory + $name) -or $url.Query -or $url.Fragment) {
            throw "URL de PDF non autorisée : $url"
        }
        $updated = [DateTimeOffset]::Parse([string]$item.pubDate, [Globalization.CultureInfo]::InvariantCulture).UtcDateTime
        $target = Join-Path $Destination $name
        if (Test-Path -LiteralPath $target) {
            $local = Get-Item -LiteralPath $target -Force
            if ($local.PSIsContainer) { throw "La destination du PDF est un dossier : $target" }
            # OneDrive utilise aussi ReparsePoint, sans être un lien symbolique.
            if ($local.LinkType -in @('SymbolicLink', 'Junction')) {
                throw "Lien symbolique non autorisé : $target"
            }
            if ($local.LastWriteTimeUtc -ge $updated) {
                $skipped++
                Write-Log "Déjà à jour : $target"
                continue
            }
        }
        $temporary = Join-Path $Destination ([IO.Path]::GetRandomFileName())
        try {
            Write-Log "Téléchargement : $url vers $target"
            Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 60 -OutFile $temporary
            $stream = [IO.File]::OpenRead($temporary)
            try {
                $header = New-Object byte[] 5
                $count = $stream.Read($header, 0, 5)
                if ($count -ne 5 -or [Text.Encoding]::ASCII.GetString($header) -ne '%PDF-') {
                    throw "Le document reçu n’est pas un PDF : $name"
                }
            } finally {
                $stream.Dispose()
            }
            (Get-Item -LiteralPath $temporary).LastWriteTimeUtc = $updated
            Move-Item -LiteralPath $temporary -Destination $target -Force
            $downloaded++
            Write-Log "Mis à jour : $target ($((Get-Item -LiteralPath $target).Length) octets)"
        } finally {
            if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
        }
    }
    if ($found -eq 0) { throw 'Le flux ne contient aucun document PDF.' }
    Write-Log "Récupération terminée : $found PDF, $downloaded téléchargés, $skipped déjà à jour."
} catch {
    Write-Log "ÉCHEC : $($_.Exception.Message)"
    Write-Log "Erreur : $($_.FullyQualifiedErrorId). Emplacement : $($_.InvocationInfo.PositionMessage)"
    Write-Log "Pile : $($_.ScriptStackTrace)"
    throw
} finally {
    Stop-Transcript | Out-Null
}
