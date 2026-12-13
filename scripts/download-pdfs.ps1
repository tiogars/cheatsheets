param(
    [string]$Destination = (Join-Path $HOME 'dev/cheatsheets'),
    [uri]$FeedUrl = 'https://tiogars.github.io/cheatsheets/rss.xml'
)

$ErrorActionPreference = 'Stop'
if ($FeedUrl.Scheme -notin @('https', 'http')) {
    throw 'Le flux doit utiliser HTTP ou HTTPS.'
}
$null = [IO.Directory]::CreateDirectory($Destination)
$Destination = (Resolve-Path -LiteralPath $Destination).Path
$settings = New-Object System.Xml.XmlReaderSettings
$settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
$settings.XmlResolver = $null
$response = Invoke-WebRequest -Uri $FeedUrl -UseBasicParsing -TimeoutSec 60
$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new([string]$response.Content), $settings)
try {
    $feed = New-Object System.Xml.XmlDocument
    $feed.Load($reader)
} finally {
    $reader.Dispose()
}
foreach ($item in $feed.rss.channel.item) {
    if ($item.enclosure.type -ne 'application/pdf') { continue }
    $url = [uri]$item.enclosure.url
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
        if ($local.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Lien symbolique non autorisé : $target"
        }
        if ($local.LastWriteTimeUtc -ge $updated) { continue }
    }
    $temporary = Join-Path $Destination ([IO.Path]::GetRandomFileName())
    try {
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
        Write-Host "Mis à jour : $target"
    } finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
    }
}
