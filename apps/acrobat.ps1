<#
.Synopsis
   Acrobat Reader (offline)
.EXAMPLE
   .\acrobat.ps1 -Lang "en"
.EXAMPLE
   .\acrobat.ps1
.REFERENCES
   https://get.adobe.com/reader/otherversions/
   https://helpx.adobe.com/acrobat/kb/download-64-bit-installer.html
   https://admdownload.adobe.com/rdcm/installers/live/readerdc64.exe
#>

[CmdletBinding()]
param(
   [Parameter(Mandatory=$false)]
   [string]$Lang = "en",
   
   [Parameter(Mandatory=$false)]
   [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "Acrobat" -Path "${PSScriptRoot}\Acrobat\Acrobat_${Lang}.exe" -Args "/sAll"

   $service = Get-Service -Name "AdobeARMService" -ErrorAction SilentlyContinue
   if ($service -ne $null) {
      $service | Stop-Service -Force | Out-Null
      $service | Set-Service -StartupType Disabled | Out-Null
   }

   $schedtasks = Get-ScheduledTask -TaskPath "\" -TaskName "Adobe Acrobat Update Task*" -ErrorAction SilentlyContinue
   if ($schedtasks -ne $null) {
      $schedtasks | Stop-ScheduledTask | Out-Null
      $schedtasks | Disable-ScheduledTask | Out-Null
   }
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }