[CmdletBinding()]
param(
    [string]$RabbitMqUrl = "http://localhost:15672",
    [string]$Username = "admin",
    [Parameter(Mandatory = $true)][string]$Password
)

$ErrorActionPreference = "Stop"
$vhost = "%2F"
$exchange = "services.events"
$services = [ordered]@{
    "order-service" = "Order Service"
    "payment-services" = "Payment Services"
    "contact-services" = "Contact Services"
    "customer-support" = "Customer Support"
    "delivery-shipping-services" = "Delivery/Shipping Services"
    "booking-appointment-services" = "Booking/Appointment Services"
    "product-catalog" = "Product Catalog"
    "user-registration-login" = "User Registration & Login"
    "order-tracking" = "Order Tracking"
    "returns-refunds" = "Returns & Refunds"
    "subscription-services" = "Subscription Services"
    "reviews-ratings" = "Reviews & Ratings"
    "live-chat" = "Live Chat"
    "notifications-email-sms" = "Notifications (Email/SMS)"
    "invoice-billing" = "Invoice & Billing"
    "wishlist" = "Wishlist"
    "search-service" = "Search Service"
    "faq-help-center" = "FAQ & Help Center"
    "profile-management" = "Profile Management"
    "loyalty-rewards" = "Loyalty & Rewards"
    "coupon-discount-management" = "Coupon & Discount Management"
    "inventory-stock-management" = "Inventory/Stock Management"
}

$token = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${Username}:${Password}"))
$headers = @{ Authorization = "Basic $token" }
$baseUrl = $RabbitMqUrl.TrimEnd("/")

function Invoke-RabbitMqApi {
    param([string]$Method, [string]$Path, [object]$Body)
    $params = @{ Method = $Method; Uri = "$baseUrl/api/$Path"; Headers = $headers; ContentType = "application/json" }
    if ($null -ne $Body) { $params.Body = $Body | ConvertTo-Json -Depth 8 -Compress }
    Invoke-RestMethod @params
}

Invoke-RabbitMqApi Put "exchanges/$vhost/$exchange" @{
    type = "direct"; durable = $true; auto_delete = $false; internal = $false; arguments = @{}
} | Out-Null

$expectedQueueNames = @()
foreach ($key in $services.Keys) {
    $queueName = "$key.queue"
    $expectedQueueNames += $queueName
    $encodedQueue = [Uri]::EscapeDataString($queueName)
    Invoke-RabbitMqApi Put "queues/$vhost/$encodedQueue" @{ durable = $true; auto_delete = $false; arguments = @{} } | Out-Null
    Invoke-RabbitMqApi Post "bindings/$vhost/e/$exchange/q/$encodedQueue" @{ routing_key = $key; arguments = @{} } | Out-Null
    Write-Host ("Configured {0,-34} queue={1}" -f $services[$key], $queueName)
}

$queues = @(Invoke-RabbitMqApi Get "queues/$vhost" $null)
$serviceQueues = @($queues | Where-Object { $expectedQueueNames -contains $_.name })
Write-Host ""
Write-Host "Exchange: $exchange"
Write-Host "Service queues found: $($serviceQueues.Count) / $($services.Count)"
Write-Host "Zabbix queue discovery will add monitoring items automatically."
if ($serviceQueues.Count -ne $services.Count) { throw "Service queue validation failed." }
