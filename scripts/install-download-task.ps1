param([string]$Destination)

$ErrorActionPreference = 'Stop'
$default = Join-Path $HOME 'dev\cheatsheets'
if (-not $PSBoundParameters.ContainsKey('Destination')) {
    $destination = Read-Host "Dossier de destination des PDF [$default]"
}
if ([string]::IsNullOrWhiteSpace($destination)) { $destination = $default }
$null = [IO.Directory]::CreateDirectory($destination)
$destination = (Resolve-Path -LiteralPath $destination).Path
$script = Join-Path $PSScriptRoot 'download-pdfs.ps1'
if (-not (Test-Path -LiteralPath $script)) { throw "Script de récupération introuvable : $script" }
if ($destination.Contains('"') -or $script.Contains('"')) { throw 'Les chemins ne doivent pas contenir de guillemets doubles.' }
$executable = Join-Path $PSHOME 'powershell.exe'
if (Test-Path -LiteralPath (Join-Path $PSHOME 'pwsh.exe')) { $executable = Join-Path $PSHOME 'pwsh.exe' }
$quotedDestination = $destination -replace '(\\+)$', '$1$1'
$arguments = '-NoProfile -NonInteractive -File "{0}" -Destination "{1}"' -f $script, $quotedDestination
$action = New-ScheduledTaskAction -Execute $executable -Argument $arguments
$trigger = New-ScheduledTaskTrigger -Daily -At '08:00'
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable
$principal = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
Register-ScheduledTask -TaskName 'Cheatsheets-PDF' -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force | Out-Null
Write-Host "Tâche quotidienne installée à 08 h (session ouverte). Destination : $destination"
Write-Host ("Journal des téléchargements : {0}" -f (Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Cheatsheets\logs\download-pdfs.log'))
Write-Host "Pour télécharger maintenant : Start-ScheduledTask -TaskName 'Cheatsheets-PDF'"
