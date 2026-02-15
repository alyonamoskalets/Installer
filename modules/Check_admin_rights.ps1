if ( !(New-Item -Path "${Env:SystemRoot}\system32\access-test.txt" -Force -ErrorAction SilentlyContinue)) {
	Write-Host "ERROR: Current shell session has no admin rights, exiting." -Foreground Red
	exit 1
} else {
    Remove-Item -Path "${Env:SystemRoot}\system32\access-test.txt" -Force -ErrorAction SilentlyContinue 
    exit 0
}