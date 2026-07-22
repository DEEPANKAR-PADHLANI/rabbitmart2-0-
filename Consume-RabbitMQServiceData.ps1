[CmdletBinding()]
param(
    [string]$RabbitMqUrl = "http://localhost:15672",
    [string]$Username = "admin",
    [string]$Password = $env:RABBITMQ_DEFAULT_PASS,
    [ValidateRange(1, 1000)][int]$MessagesPerService = 20,
    [switch]$Continuous,
    [ValidateRange(1, 3600)][int]$IntervalSeconds = 1,
    [switch]$ShowPayload
)

$ErrorActionPreference = "Stop"
$queueNames = @(
    "order-service.queue","payment-services.queue","contact-services.queue",
    "customer-support.queue","delivery-shipping-services.queue",
    "booking-appointment-services.queue","product-catalog.queue",
    "user-registration-login.queue","order-tracking.queue","returns-refunds.queue",
    "subscription-services.queue","reviews-ratings.queue","live-chat.queue",
    "notifications-email-sms.queue","invoice-billing.queue","wishlist.queue",
    "search-service.queue","faq-help-center.queue","profile-management.queue",
    "loyalty-rewards.queue","coupon-discount-management.queue",
    "inventory-stock-management.queue"
)

if ([string]::IsNullOrWhiteSpace($Password)) {
    $envFile = Join-Path (Split-Path $PSScriptRoot -Parent) ".env"
    if (Test-Path $envFile) {
        $line = Get-Content $envFile | Where-Object { $_ -like "RABBITMQ_DEFAULT_PASS=*" } | Select-Object -First 1
        if ($line) { $Password = ($line -split "=", 2)[1] }
    }
}
if ([string]::IsNullOrWhiteSpace($Password)) { throw "RabbitMQ password was not supplied." }

$token = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${Username}:${Password}"))
$headers = @{ Authorization = "Basic $token" }
$apiBase = "$($RabbitMqUrl.TrimEnd('/'))/api/queues/%2F"

function Consume-Batch {
    $total = 0
    foreach ($queueName in $queueNames) {
        $encodedQueue = [Uri]::EscapeDataString($queueName)
        $request = @{
            count = $MessagesPerService
            ackmode = "ack_requeue_false"
            encoding = "auto"
            truncate = 50000
        } | ConvertTo-Json -Compress
        $messages = Invoke-RestMethod -Method Post -Uri "$apiBase/$encodedQueue/get" -Headers $headers -ContentType "application/json" -Body $request
        $count = if ($null -eq $messages) { 0 } else { $messages.Count }
        $total += $count
        Write-Host ("Consumed and acknowledged {0,4} <- {1}" -f $count, $queueName)
        if ($ShowPayload -and $count -gt 0) {
            $messages | ForEach-Object { Write-Host ("  {0}" -f $_.payload) }
        }
    }
    Write-Host ("Batch complete: {0} messages acknowledged at {1}" -f $total, (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
}

do {
    Consume-Batch
    if ($Continuous) {
        Write-Host "Next consume cycle in $IntervalSeconds second(s). Press Ctrl+C to stop."
        Start-Sleep -Seconds $IntervalSeconds
    }
} while ($Continuous)
