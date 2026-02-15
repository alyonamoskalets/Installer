<#
.Synopsis
   Nomacs
.EXAMPLE
   .\nomacs.ps1 -Lang "en"
.EXAMPLE
   .\nomacs.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   $filename = "${PSScriptRoot}\Nomacs\Nomacs.msi"
   if (-not (Test-Path "${filename}")) {
      Invoke-WebRequest -UserAgent "Wget" -Uri "https://github.com/nomacs/nomacs/releases/latest/download/nomacs-setup-x64.msi" -OutFile "${filename}"
   }
   & "${Ext}\Install.ps1" -Name "Nomacs" -Path "${Env:SystemRoot}\System32\msiexec.exe" -Args "/i ${filename} /qn /norestart"

   Start-Process -Filepath "${Env:ProgramFiles}\nomacs\bin\nomacs.exe" -ErrorAction Stop
   & "${Ext}\Stop_process.ps1" -Name "nomacs" -Timeout 5

   $config_file = "${Env:AppData}\nomacs\Image Lounge\settings.ini"
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("checkForUpdates=true","checkForUpdates=false") -Force | Out-Null
   Add-Content -Path "${config_file}" -Value "[GlobalSettings]" -Force | Out-Null
   Add-Content -Path "${config_file}" -Value "language=${Lang}" -Force | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }