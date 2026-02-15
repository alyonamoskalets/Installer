<#
.Synopsis
   Install the specified application
.EXAMPLE
   .\install.ps1 -Name "MyApp" -Path "C:\Path\to\exe"
.EXAMPLE
   .\install.ps1 -Name "MyApp" -Path "C:\Path\to\exe" -Args "/S"
.EXAMPLE
   .\install.ps1 -Name "MyApp" -Path "C:\Path\to\exe" -Args "/S" -Check:$false
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$Args,

    [Parameter(Mandatory = $false)]
    [switch]$Check = $true,

    [Parameter(Mandatory = $false)]
    [switch]$Clean = $true,

    [Parameter(Mandatory = $false)]
    [switch]$Wait = $true 
)


Write-Host "INFO: Installing ${Name}..." -Foreground Magenta
$ArgList = ${Args}.Split(" ")

if ($Wait) {
   Start-Process -FilePath "${Path}" -ArgumentList $ArgList -Wait -NoNewWindow -ErrorAction Stop
} else {
   Start-Process -FilePath "${Path}" -ArgumentList $ArgList -NoNewWindow -ErrorAction Stop
}

if ($Check) {
  $check1 = Get-ChildItem -Path "${Env:ProgramFiles}\" -Recurse -Depth 1 | Where-Object { $_.Name -like "${Name}*" } | Select-Object -ExpandProperty Name
  $check2 = Get-ChildItem -Path "${Env:ProgramFiles(x86)}\" -Recurse -Depth 1  | Where-Object { $_.Name -like "${Name}*" } | Select-Object -ExpandProperty Name
  if ( ($check1 -eq $null) -And ($check2 -eq $null) ) { throw "ERROR: Cannot install ${Name}" }
}

if ($Clean) { & "${PSScriptRoot}\Remove_shortcut.ps1" -Name "${Name}" }

exit