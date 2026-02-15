<#
.Synopsis
   VLC (offline)
.EXAMPLE
   .\vlc.ps1 -Lang "en"
.EXAMPLE
   .\vlc.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "VLC" -Path "${PSScriptRoot}\VLC\vlc-3.0.23-win32.exe" -Args "/S"

   New-Item -Path "Registry::HKEY_CURRENT_USER\Software\VideoLAN" -Force | Out-Null
   New-Item -Path "Registry::HKEY_CURRENT_USER\Software\VideoLAN\VLC" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\VideoLAN\VLC" -Name "Lang" -PropertyType String -Value "${Lang}" -Force | Out-Null

   $config_file = "${Env:AppData}\vlc\vlcrc"
   New-Item -Path "${Env:AppData}\vlc" -ItemType Directory -Force | Out-Null
   Copy-Item -Path "${PSScriptRoot}\VLC\vlcrc" -Destination "${config_file}" -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("qt-updates-days=3","qt-updates-days=0") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("qt-updates-notif=1","qt-updates-notif=0") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("qt-system-tray=1","qt-system-tray=0") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("qt-system-tray=1","qt-system-tray=0") -Force | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }