<#
.Synopsis
   ClassicShell
.EXAMPLE
   .\classicshell.ps1 -Lang "en"
.EXAMPLE
   .\classicshell.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   if ("${Lang}" -eq "ru") { $filename = "ClassicShellSetup_4_3_1-ru.exe" }
   if ("${Lang}" -eq "en") { $filename = "ClassicShellSetup_4_3_1.exe" }
   Invoke-WebRequest -UserAgent "Wget" -Uri "https://sourceforge.net/projects/classicshell/files/Version%204.3.1%20general%20release/${filename}/download" -OutFile "${PSScriptRoot}\ClassicShell\${filename}"
   & "${Ext}\Install.ps1" -Name "Classic Shell" -Path "${PSScriptRoot}\ClassicShell\${filename}" -Args "/qn ADDLOCAL=ClassicStartMenu NOSTART=1"

   New-Item -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu" -Force | Out-Null
   New-Item -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "MenuItems7" -PropertyType MultiString -Value @("Item1.Command=user_files","Item1.Settings=NOEXPAND","Item2.Command=user_documents","Item2.Settings=ITEM_DISABLED","Item3.Command=user_pictures","Item3.Settings=ITEM_DISABLED","Item4.Command=user_music","Item4.Settings=ITEM_DISABLED","Item5.Command=user_videos","Item5.Settings=ITEM_DISABLED","Item6.Command=downloads","Item6.Settings=ITEM_DISABLED","Item7.Command=homegroup","Item7.Settings=ITEM_DISABLED","Item8.Command=separator","Item9.Command=games","Item9.Settings=TRACK_RECENT|NOEXPAND|ITEM_DISABLED","Item10.Command=favorites","Item10.Settings=ITEM_DISABLED","Item11.Command=recent_documents","Item11.Settings=ITEM_DISABLED","Item12.Command=computer","Item12.Settings=NOEXPAND","Item13.Command=network","Item13.Settings=ITEM_DISABLED","Item14.Command=network_connections","Item14.Settings=ITEM_DISABLED","Item15.Command=separator","Item16.Command=control_panel","Item16.Settings=TRACK_RECENT","Item17.Command=pc_settings","Item17.Settings=TRACK_RECENT","Item18.Command=admin","Item18.Settings=TRACK_RECENT|ITEM_DISABLED","Item19.Command=devices","Item19.Settings=NOEXPAND","Item20.Command=defaults","Item21.Command=help","Item21.Settings=ITEM_DISABLED","Item22.Command=run","Item23.Command=apps","Item23.Settings=ITEM_DISABLED","Item24.Command=windows_security") -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "CheckWinUpdates" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "HighlightNew" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "HighlightNewApps" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "RecentPrograms" -PropertyType String -Value "None" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "ShiftClick" -PropertyType String -Value "Nothing" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "ShiftWin" -PropertyType String -Value "Nothing" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "SkipMetro" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\IvoSoft\ClassicStartMenu\Settings" -Name "StartScreenShortcut" -PropertyType DWord -Value 0 -Force | Out-Null

   Start-Process -FilePath "${Env:ProgramFiles}\Classic Shell\ClassicStartMenu.exe" -ErrorAction Stop
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }