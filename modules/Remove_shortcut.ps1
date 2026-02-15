<#
.Synopsis
   Removes all shortcuts of the specified application
.EXAMPLE
   .\Remove_shortcut.ps1 -Name "MyApp"
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$Name
)

Get-ChildItem -Path "${Env:SystemDrive}\Users\*\Desktop" -Recurse -Force -Filter "*${Name}*" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue