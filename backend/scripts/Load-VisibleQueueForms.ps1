[CmdletBinding()]
param(
  [ValidateRange(1,10000)][int]$FormsPerService=100,
  [ValidateRange(1,3600)][int]$IntervalSeconds=1,
  [ValidateRange(1,300)][int]$DrainTimeoutSeconds=30,
  [string]$RabbitMqUrl='http://localhost:15672',
  [string]$RabbitMqUser='admin',
  [string]$RabbitMqPassword='admin_password_change_me'
)
$ErrorActionPreference='Stop'
$queueNames=@('order-service.queue','payment-services.queue','contact-services.queue','customer-support.queue','delivery-shipping-services.queue','booking-appointment-services.queue','product-catalog.queue','user-registration-login.queue','order-tracking.queue','returns-refunds.queue','subscription-services.queue','reviews-ratings.queue','live-chat.queue','notifications-email-sms.queue','invoice-billing.queue','wishlist.queue','search-service.queue','faq-help-center.queue','profile-management.queue','loyalty-rewards.queue','coupon-discount-management.queue','inventory-stock-management.queue')
$token=[Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${RabbitMqUser}:${RabbitMqPassword}"));$headers=@{Authorization="Basic $token"};$base=$RabbitMqUrl.TrimEnd('/')
function Queues{Invoke-RestMethod -Uri "$base/api/queues/%2F" -Headers $headers}
Write-Host 'Waiting for existing service messages to finish before stopping consumers...'
$deadline=(Get-Date).AddSeconds($DrainTimeoutSeconds)
do{$all=Queues;$service=@($all|Where-Object{$queueNames-contains $_.name});$pending=($service.messages_ready|Measure-Object -Sum).Sum+($service.messages_unacknowledged|Measure-Object -Sum).Sum;if($pending-eq 0){break};Start-Sleep 1}while((Get-Date)-lt $deadline)
if($pending-gt 0){Write-Warning "$pending existing messages remain; they will be kept and the new forms will be added."}
$consumers=@(Get-CimInstance Win32_Process|Where-Object{$_.Name-eq 'node.exe' -and $_.CommandLine-match 'D:\\rabbitmq\\scripts\\amqp-consumer\\consumer.js'})
foreach($consumer in $consumers){Stop-Process -Id $consumer.ProcessId -Force;Write-Host "Stopped demo consumer PID $($consumer.ProcessId)."}
Start-Sleep 2
$generator=Join-Path $PSScriptRoot 'Submit-AllServiceForms.ps1'
& $generator -FormsPerService $FormsPerService -IntervalSeconds $IntervalSeconds
if($LASTEXITCODE-ne 0){exit $LASTEXITCODE}
$all=Queues;$service=@($all|Where-Object{$queueNames-contains $_.name}|Sort-Object name);$totalReady=($service.messages_ready|Measure-Object -Sum).Sum;$below=@($service|Where-Object{$_.messages_ready-lt $FormsPerService})
Write-Host '';Write-Host 'Visible queue load completed.';Write-Host "Service queues: $($service.Count)";Write-Host "Expected new forms: $($queueNames.Count*$FormsPerService)";Write-Host "Total Ready messages now: $totalReady";Write-Host 'The consumer remains stopped so the messages stay visible.'
$service|Select-Object name,messages_ready,messages_unacknowledged|Format-Table -AutoSize
if($below.Count-gt 0){Write-Warning "$($below.Count) queue(s) contain fewer than $FormsPerService Ready messages."}
