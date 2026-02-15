<#
.Synopsis
   Greenshot (offline)
.EXAMPLE
   .\greenshot.ps1 -Lang "en"
.EXAMPLE
   .\greenshot.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try{
   & "${Ext}\Install.ps1" -Name "Greenshot" -Path "${PSScriptRoot}\Greenshot\Greenshot.exe" -Args "/VERYSILENT /NORESTART /ALLUSERS /SUPPRESSMSGBOXES" -Wait:$false -Check:$false
   while ((Get-Process -Name "Greenshot" -ErrorAction SilentlyContinue) -eq $null) { Write-Output "" | Out-Null }

   & "${Ext}\Stop_process.ps1" -Name "Greenshot" -Timeout 5

   $config_dir = "${Env:AppData}\Greenshot"
   $config_file = "${config_dir}\Greenshot.ini"
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("Destinations=Picker","Destinations=Clipboard") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("CaptureMousepointer=True","CaptureMousepointer=False") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("ShowTrayNotification=True","ShowTrayNotification=False") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("OutputFileCopyPathToClipboard=True","OutputFileCopyPathToClipboard=False") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("OutputFileJpegQuality=80","OutputFileJpegQuality=100") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("UseProxy=True","UseProxy=False") -Force | Out-Null
   Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("UpdateCheckInterval=14","UpdateCheckInterval=0") -Force | Out-Null

   if ("${Lang}" -eq "ru") {
      Copy-Item -Path "${PSScriptRoot}\Greenshot\ru\language-ru-RU.xml" -Destination "${Env:ProgramFiles}\Greenshot\Languages" -Force | Out-Null
      Copy-Item -Path "${PSScriptRoot}\Greenshot\ru\help-ru-RU.html" -Destination "${Env:ProgramFiles}\Greenshot\Languages" -Force | Out-Null
      Set-Content -Path "${config_file}" (Get-Content "${config_file}" -Raw).Replace("Language=en","Language=ru-RU") -Encoding UTF8 -Force | Out-Null
   }

   Start-Process -FilePath "${Env:ProgramFiles}\Greenshot\Greenshot.exe" -ErrorAction Stop
   
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }