[CmdletBinding()]
param(
    [string]$RabbitMqUrl = "http://localhost:15672",
    [string]$Username = "admin",
    [Parameter(Mandatory = $true)][string]$Password
)

$ErrorActionPreference = "Stop"
$vhost = "%2F"
$exchangeName = "services.events"

$services = @(
    @{ Key = "order-service"; Name = "Order Service" },
    @{ Key = "payment-services"; Name = "Payment Services" },
    @{ Key = "contact-services"; Name = "Contact Services" },
    @{ Key = "customer-support"; Name = "Customer Support" },
    @{ Key = "delivery-shipping-services"; Name = "Delivery/Shipping Services" },
    @{ Key = "booking-appointment-services"; Name = "Booking/Appointment Services" },
    @{ Key = "product-catalog"; Name = "Product Catalog" },
    @{ Key = "user-registration-login"; Name = "User Registration & Login" },
    @{ Key = "order-tracking"; Name = "Order Tracking" },
    @{ Key = "returns-refunds"; Name = "Returns & Refunds" },
    @{ Key = "subscription-services"; Name = "Subscription Services" },
    @{ Key = "reviews-ratings"; Name = "Reviews & Ratings" },
    @{ Key = "live-chat"; Name = "Live Chat" },
    @{ Key = "notifications-email-sms"; Name = "Notifications (Email/SMS)" },
    @{ Key = "invoice-billing"; Name = "Invoice & Billing" },
    @{ Key = "wishlist"; Name = "Wishlist" },
    @{ Key = "search-service"; Name = "Search Service" },
    @{ Key = "faq-help-center"; Name = "FAQ & Help Center" },
    @{ Key = "profile-management"; Name = "Profile Management" },
    @{ Key = "loyalty-rewards"; Name = "Loyalty & Rewards" },
    @{ Key = "coupon-discount-management"; Name = "Coupon & Discount Management" },
    @{ Key = "inventory-stock-management"; Name = "Inventory/Stock Management" }
)

$token = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${Username}:${Password}"))
$headers = @{ Authorization = "Basic $token" }
$baseUrl = $RabbitMqUrl.TrimEnd("/")

function Invoke-RabbitMqApi {
    param(
        [Parameter(Mandatory = $true)][ValidateSet("Get", "Put", "Post")][string]$Method,
        [Parameter(Mandatory = $true)][string]$Path,
        [object]$Body
    )

    $params = @{
        Method = $Method
        Uri = "$baseUrl/api/$Path"
        Headers = $headers
        ContentType = "application/json"
    }
    if ($null -ne $Body) {
        $params.Body = $Body | ConvertTo-Json -Depth 10 -Compress
    }
    Invoke-RestMethod @params
}

Invoke-RabbitMqApi -Method Put -Path "exchanges/$vhost/$exchangeName" -Body @{
    type = "direct"
    durable = $true
    auto_delete = $false
    internal = $false
    arguments = @{}
} | Out-Null

foreach ($service in $services) {
    $queueName = "$($service.Key).queue"
    $encodedQueue = [Uri]::EscapeDataString($queueName)

    Invoke-RabbitMqApi -Method Put -Path "queues/$vhost/$encodedQueue" -Body @{
        durable = $true
        auto_delete = $false
        arguments = @{}
    } | Out-Null

    Invoke-RabbitMqApi -Method Post -Path "bindings/$vhost/e/$exchangeName/q/$encodedQueue" -Body @{
        routing_key = $service.Key
        arguments = @{}
    } | Out-Null

    Write-Host ("Configured {0,-34} queue={1}" -f $service.Name, $queueName)
}

$queues = @(Invoke-RabbitMqApi -Method Get -Path "queues/$vhost")
$serviceQueues = @($queues | Where-Object { $_.name -like "*.queue" -and $services.Key -contains $_.name.Substring(0, $_.name.Length - 6) })

Write-Host ""
Write-Host "RabbitMQ service provisioning complete."
Write-Host "Exchange: $exchangeName"
Write-Host "Service queues found: $($serviceQueues.Count) / $($services.Count)"
Write-Host "Zabbix queue discovery will add monitoring items automatically."

if ($serviceQueues.Count -ne $services.Count) {
    throw "Expected $($services.Count) service queues but found $($serviceQueues.Count)."
}
