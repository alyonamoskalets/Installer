<#
.Synopsis
   Restarts a process found by its name
.EXAMPLE
   .\Restart_process -Timeout 3
.EXAMPLE
   .\Restart_process.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$Name,

  [Parameter(Mandatory=$false)]
  [int]$Timeout = 3
)

Start-Sleep -Seconds $Timeout
$process = (Get-Process -Name "${Name}").Id
Stop-Process -Id $process -Force
Wait-Process -Id $process