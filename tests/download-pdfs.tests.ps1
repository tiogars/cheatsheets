$ErrorActionPreference = 'Stop'
$downloader = Join-Path $PSScriptRoot '..\scripts\download-pdfs.ps1'
$root = Join-Path ([IO.Path]::GetTempPath()) ('cheatsheets-tests-' + [guid]::NewGuid())
$destination = Join-Path $root 'PDF avec espaces'
$log = Join-Path $root 'logs\download.log'
$testState = @{
    PdfRequests = 0
    InvalidPdf = $false
    NetworkFailure = $false
    PdfUrl = 'https://tiogars.github.io/cheatsheets/test.pdf'
    EmptyFeed = $false
    ReparseType = $null
}

function Get-Item {
    param($LiteralPath, [switch]$Force)
    if ($testState.ReparseType -and $LiteralPath -eq (Join-Path $destination 'test.pdf')) {
        $linkType = if ($testState.ReparseType -eq 'SymbolicLink') { 'SymbolicLink' } else { $null }
        return [pscustomobject]@{
            PSIsContainer = $false
            Attributes = [IO.FileAttributes]::ReparsePoint
            LinkType = $linkType
            LastWriteTimeUtc = [DateTimeOffset]::Parse('2026-12-13T00:00:00Z').UtcDateTime
        }
    }
    Microsoft.PowerShell.Management\Get-Item -LiteralPath $LiteralPath -Force:$Force
}

function Invoke-WebRequest {
    param($Uri, [switch]$UseBasicParsing, $TimeoutSec, $OutFile)
    if ($testState.NetworkFailure) { throw 'Erreur réseau simulée' }
    if ($Uri.AbsoluteUri -eq 'https://cheatsheets.tiogars.fr/rss.xml') {
        $items = if ($testState.EmptyFeed) { '' } else {
            "<item><pubDate>Sun, 13 Dec 2026 00:00:00 GMT</pubDate><enclosure type=`"application/pdf`" url=`"$($testState.PdfUrl)`"/></item>"
        }
        return [pscustomobject]@{ StatusCode = 200; Content = "<rss><channel>$items</channel></rss>" }
    }
    if ($Uri.AbsoluteUri -ne 'https://cheatsheets.tiogars.fr/test.pdf') {
        throw "Requête inattendue : $Uri"
    }
    $testState.PdfRequests++
    $content = if ($testState.InvalidPdf) { 'Pas un PDF' } else { '%PDF-1.4 test' }
    [IO.File]::WriteAllText($OutFile, $content)
}

function Assert([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Assert-Failure([string]$Expected) {
    $failure = $null
    try {
        & $downloader -Destination $destination -LogPath $log
    } catch {
        $failure = $_.Exception.Message
    }
    Assert ($null -ne $failure -and $failure.Contains($Expected)) "Erreur attendue : $Expected ; reçue : $failure"
    Assert ((Get-Content -LiteralPath $log -Raw).Contains($Expected)) "Erreur absente du journal : $Expected"
}

try {
    & $downloader -Destination $destination -LogPath $log -FeedUrl 'https://tiogars.github.io/cheatsheets/rss.xml'
    $target = Join-Path $destination 'test.pdf'
    Assert ((Get-Content -LiteralPath $target -Raw) -eq '%PDF-1.4 test') 'Le PDF doit être téléchargé depuis le domaine HTTPS actuel.'
    $expectedDate = [DateTimeOffset]::Parse('2026-12-13T00:00:00Z').UtcDateTime
    Assert ((Get-Item -LiteralPath $target).LastWriteTimeUtc -eq $expectedDate) 'La date du flux doit être conservée.'
    & $downloader -Destination $destination -LogPath $log
    Assert ($testState.PdfRequests -eq 1) 'Un PDF à jour ne doit pas être téléchargé à nouveau.'
    Assert ((Get-Content -LiteralPath $log -Raw).Contains('1 déjà à jour')) 'Le bilan doit être journalisé.'

    $testState.ReparseType = 'Cloud'
    & $downloader -Destination $destination -LogPath $log
    Assert ($testState.PdfRequests -eq 1) 'Un fichier OneDrive à jour doit être accepté.'
    $testState.ReparseType = 'SymbolicLink'
    Assert-Failure 'Lien symbolique non autorisé'
    $testState.ReparseType = $null

    (Get-Item -LiteralPath $target).LastWriteTimeUtc = [datetime]'2000-01-01'
    $testState.InvalidPdf = $true
    Assert-Failure "n’est pas un PDF"
    Assert ((Get-Content -LiteralPath $target -Raw) -eq '%PDF-1.4 test') 'Une réponse invalide ne doit pas remplacer le PDF existant.'
    Assert (@(Get-ChildItem -LiteralPath $destination).Count -eq 1) 'Le fichier temporaire doit être supprimé après un échec.'

    $testState.InvalidPdf = $false
    $testState.PdfUrl = 'https://example.org/test.pdf'
    Assert-Failure 'URL de PDF non autorisée'
    Assert ($testState.PdfRequests -eq 2) 'Une URL non autorisée ne doit pas être téléchargée.'

    $testState.EmptyFeed = $true
    Assert-Failure 'aucun document PDF'
    $testState.NetworkFailure = $true
    Assert-Failure 'Erreur réseau simulée'
    Write-Host 'Tests du récupérateur réussis.'
} finally {
    if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force }
}
