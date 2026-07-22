[CmdletBinding()]
param(
  [ValidatePattern('^(?:[01]\d|2[0-3]):[0-5]\d$')][string]$RunAt='23:41',
  [ValidateRange(1,10000)][int]$FormsPerService=20,
  [ValidateRange(1,3600)][int]$IntervalSeconds=1
)
$ErrorActionPreference='Stop'
$now=Get-Date
$parts=$RunAt.Split(':')
$target=$now.Date.AddHours([int]$parts[0]).AddMinutes([int]$parts[1])
if($now.ToString('HH:mm')-eq $RunAt){$target=$now}
elseif($target-le $now){$target=$target.AddDays(1)}
$wait=[math]::Max(0,[math]::Ceiling(($target-$now).TotalSeconds))
Write-Host "Current time: $($now.ToString('yyyy-MM-dd HH:mm:ss'))"
Write-Host "Scheduled run: $($target.ToString('yyyy-MM-dd HH:mm:ss'))"
if($wait-gt 0){Write-Host "Waiting $wait second(s). Press Ctrl+C to cancel.";Start-Sleep -Seconds $wait}
$generator=Join-Path $PSScriptRoot 'Submit-AllServiceForms.ps1'
& $generator -FormsPerService $FormsPerService -IntervalSeconds $IntervalSeconds
if($LASTEXITCODE-ne 0){exit $LASTEXITCODE}
Write-Host "Scheduled form generation completed."
