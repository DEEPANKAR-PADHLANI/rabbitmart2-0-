[CmdletBinding()]
param(
    [string]$RabbitMqUrl = "http://localhost:15672",
    [string]$Username = "admin",
    [string]$Password = $env:RABBITMQ_DEFAULT_PASS,
    [ValidateRange(1, 1000)][int]$MessagesPerService = 5,
    [switch]$Continuous,
    [ValidateRange(1, 3600)][int]$IntervalSeconds = 5
)

$ErrorActionPreference = "Stop"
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

if ([string]::IsNullOrWhiteSpace($Password)) {
    $envFile = Join-Path (Split-Path $PSScriptRoot -Parent) ".env"
    if (Test-Path $envFile) {
        $passwordLine = Get-Content $envFile | Where-Object { $_ -like "RABBITMQ_DEFAULT_PASS=*" } | Select-Object -First 1
        if ($passwordLine) { $Password = ($passwordLine -split "=", 2)[1] }
    }
}
if ([string]::IsNullOrWhiteSpace($Password)) {
    throw "RabbitMQ password was not supplied and RABBITMQ_DEFAULT_PASS was not found."
}

$token = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${Username}:${Password}"))
$headers = @{ Authorization = "Basic $token" }
$publishUrl = "$($RabbitMqUrl.TrimEnd('/'))/api/exchanges/%2F/$exchange/publish"
$random = [Random]::new()

function New-ServiceData {
    param([string]$Key, [int]$Sequence)
    $orderId = "NX-$($random.Next(10000,99999))"
    switch ($Key) {
        "order-service" { return @{ order_id=$orderId; customer_id="CUS-$($random.Next(1000,9999))"; items=$random.Next(1,5); total=$random.Next(499,9999); currency="INR"; status="created" } }
        "payment-services" { return @{ payment_id="PAY-$([guid]::NewGuid().ToString('N').Substring(0,10))"; order_id=$orderId; amount=$random.Next(499,9999); method=@("UPI","card","wallet")[$random.Next(0,3)]; status="authorized" } }
        "contact-services" { return @{ contact_id="CON-$Sequence"; channel="web"; subject="Product enquiry"; status="new" } }
        "customer-support" { return @{ ticket_id="TKT-$($random.Next(10000,99999))"; priority=@("low","medium","high")[$random.Next(0,3)]; category="order"; status="open" } }
        "delivery-shipping-services" { return @{ shipment_id="SHP-$($random.Next(10000,99999))"; order_id=$orderId; carrier="Nexa Express"; status="dispatched"; eta_days=$random.Next(1,6) } }
        "booking-appointment-services" { return @{ booking_id="BKG-$($random.Next(10000,99999))"; appointment_type="consultation"; scheduled_for=(Get-Date).AddDays($random.Next(1,15)).ToString("o"); status="confirmed" } }
        "product-catalog" { return @{ product_id="SKU-$($random.Next(1000,9999))"; name="Demo Product $Sequence"; category="Electronics"; price=$random.Next(499,9999); currency="INR"; active=$true } }
        "user-registration-login" { return @{ user_id="USR-$($random.Next(10000,99999))"; action=@("registered","login")[$random.Next(0,2)]; email_verified=$true } }
        "order-tracking" { return @{ order_id=$orderId; tracking_id="TRK-$($random.Next(100000,999999))"; location="Local delivery center"; status="in_transit" } }
        "returns-refunds" { return @{ return_id="RET-$($random.Next(10000,99999))"; order_id=$orderId; reason="item_not_required"; refund_amount=$random.Next(499,4999); status="requested" } }
        "subscription-services" { return @{ subscription_id="SUB-$($random.Next(10000,99999))"; plan="Nexa Plus"; billing_cycle="monthly"; status="active" } }
        "reviews-ratings" { return @{ review_id="REV-$($random.Next(10000,99999))"; product_id="SKU-$($random.Next(1000,9999))"; rating=$random.Next(3,6); status="published" } }
        "live-chat" { return @{ session_id="CHAT-$($random.Next(10000,99999))"; agent="Maya"; message_count=$random.Next(1,10); status="open" } }
        "notifications-email-sms" { return @{ notification_id="NTF-$($random.Next(10000,99999))"; channel=@("email","sms")[$random.Next(0,2)]; template="order_update"; status="queued" } }
        "invoice-billing" { return @{ invoice_id="INV-2026-$($random.Next(1000,9999))"; order_id=$orderId; amount=$random.Next(499,9999); currency="INR"; status="issued" } }
        "wishlist" { return @{ user_id="USR-$($random.Next(10000,99999))"; product_id="SKU-$($random.Next(1000,9999))"; action="added" } }
        "search-service" { return @{ query=@("headphones","travel backpack","smart watch")[$random.Next(0,3)]; results=$random.Next(1,100); response_ms=$random.Next(10,250) } }
        "faq-help-center" { return @{ article_id="FAQ-$($random.Next(100,999))"; topic="order tracking"; action="viewed"; helpful=$true } }
        "profile-management" { return @{ user_id="USR-$($random.Next(10000,99999))"; fields_changed=@("address","mobile"); action="updated" } }
        "loyalty-rewards" { return @{ member_id="MEM-$($random.Next(10000,99999))"; points_earned=$random.Next(10,500); balance=$random.Next(500,5000); tier="gold" } }
        "coupon-discount-management" { return @{ coupon="NEXA$($random.Next(10,50))"; discount_percent=$random.Next(10,40); action="applied"; order_id=$orderId } }
        "inventory-stock-management" { return @{ sku="SKU-$($random.Next(1000,9999))"; warehouse="DEL-01"; available=$random.Next(0,500); reserved=$random.Next(0,30); action="stock_checked" } }
    }
}

function Publish-Batch {
    $published = 0
    foreach ($key in $services.Keys) {
        for ($i = 1; $i -le $MessagesPerService; $i++) {
            $payload = @{
                event_id = [guid]::NewGuid().ToString()
                event_type = "$key.demo-event"
                service = $services[$key]
                routing_key = $key
                created_at = (Get-Date).ToUniversalTime().ToString("o")
                source = "rabbitmq-demo-producer"
                data = New-ServiceData -Key $key -Sequence $i
            } | ConvertTo-Json -Depth 8 -Compress
            $request = @{
                properties = @{ delivery_mode=2; content_type="application/json"; headers=@{ demo=$true; service=$key } }
                routing_key = $key
                payload = $payload
                payload_encoding = "string"
            } | ConvertTo-Json -Depth 10 -Compress
            $result = Invoke-RestMethod -Method Post -Uri $publishUrl -Headers $headers -ContentType "application/json" -Body $request
            if (-not $result.routed) { throw "RabbitMQ did not route message for '$key'." }
            $published++
        }
        Write-Host ("Published {0,4} message(s) -> {1}.queue" -f $MessagesPerService, $key)
    }
    Write-Host ("Batch complete: {0} messages published at {1}" -f $published, (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
}

do {
    Publish-Batch
    if ($Continuous) {
        Write-Host "Next batch in $IntervalSeconds second(s). Press Ctrl+C to stop."
        Start-Sleep -Seconds $IntervalSeconds
    }
} while ($Continuous)
