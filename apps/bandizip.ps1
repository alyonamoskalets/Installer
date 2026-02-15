<#
.Synopsis
   Bandizip (offline)
.EXAMPLE
   .\bandizip.ps1 -Lang "en"
.EXAMPLE
   .\bandizip.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "Bandizip" -Path "${PSScriptRoot}\Bandizip\Bandizip.exe" -Args "/S"

   New-Item -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Force | Out-Null
   if ("${Lang}" -eq "en") { New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "language" -PropertyType String -Value "english" -Force | Out-Null }
   if ("${Lang}" -eq "ru") { New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "language" -PropertyType String -Value "russian" -Force | Out-Null }
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "bCheckUpdate" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "bCheckUpdateMinor" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shellOpenOpr" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shellOpenDelArchiveAfterExtract" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractHere" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractAuto" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractSub" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractHere_Del" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractAuto_Del" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractSub_Del" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractDlg" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ExtractAsAdmin" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_TestArchive" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_OpenArchive" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_Preview" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_PreviewSize" -PropertyType DWord -Value 6 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_PreviewWithTree" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingAsFileName" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingAndEmail" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingZipx" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingExe" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingTar" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingTgz" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingLzh" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingIso" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_Archiving7z" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingGZ" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingXZ" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingEach" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingEach7z" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingPopup" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingAsAdmin" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ArchivingDate" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_CreateNewFolder" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_OpenCmd" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_DoNotUse" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ShowSubmenu" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_HideIcon" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_CheckArchiveDeep" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_ShowCompressMenu2Archive" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_UseSelectedFileName" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "shell_UseDropHandler" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "enterFolderWhenRootFolderIsOnlyOne" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "openFolderWhenComplete" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "doNotCloseExtractDlg" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "doNotCloseCompressDlg" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "deleteTempFileWhenChildProcessExit" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "bUseTrashWhenDelete" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "bSaveRecentFileList" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "bOpenArchiveWithShareDelete" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "bShowStartScreen" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Software\Bandizip" -Name "bDeleteOutfileWhenUserCancel" -PropertyType DWord -Value 1 -Force | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }