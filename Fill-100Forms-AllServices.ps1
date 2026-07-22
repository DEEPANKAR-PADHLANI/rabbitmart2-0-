[CmdletBinding()]
param(
  [ValidateRange(1,3600)]
  [int]$IntervalSeconds = 1
)

$loader = Join-Path $PSScriptRoot 'backend\scripts\Load-VisibleQueueForms.ps1'
if (-not (Test-Path -LiteralPath $loader)) {
  throw "Visible queue loader not found: $loader"
}

Write-Host 'Submitting 100 forms to each of 22 services and keeping them visible in Ready (2,200 total)...'
& $loader -FormsPerService 100 -IntervalSeconds $IntervalSeconds
