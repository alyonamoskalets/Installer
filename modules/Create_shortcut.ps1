<#
.Synopsis
   Creates a shortcut to the specified target
.EXAMPLE
   .\Create_shortcut.ps1 -Path "${Env:UserProfile}\Desktop\Downloads.lnk" -TargetPath "${Env:UserProfile}\Downloads"
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$Path,

  [Parameter(Mandatory=$true)]
  [string]$TargetPath
)

$sc = (New-Object -ComObject WScript.Shell).CreateShortcut("${Path}")
$sc.TargetPath = "${TargetPath}"
$sc.Save()