[CmdletBinding()]
param(
  [string]$WebsiteUrl="http://localhost:8085",
  [ValidateRange(1,10000)][int]$FormsPerService=100,
  [ValidateRange(1,3600)][int]$IntervalSeconds=1,
  [string[]]$Services=@('order-service','payment-services','contact-services','customer-support','delivery-shipping-services','booking-appointment-services','product-catalog','user-registration-login','order-tracking','returns-refunds','subscription-services','reviews-ratings','live-chat','notifications-email-sms','invoice-billing','wishlist','search-service','faq-help-center','profile-management','loyalty-rewards','coupon-discount-management','inventory-stock-management')
)
$ErrorActionPreference='Stop';$base=$WebsiteUrl.TrimEnd('/');$success=0;$failed=0;$random=[Random]::new()
function New-Form([string]$service,[int]$round){
  $common=@{form_id=[guid]::NewGuid().ToString();round=$round;customer_id="CUS-$($random.Next(1000,9999))";customer_name="Customer $round";email="customer$round@example.com";status='submitted'}
  switch($service){
    'booking-appointment-services'{$common.service='Personal consultation';$common.date=(Get-Date).AddDays(($round%20)+1).ToString('yyyy-MM-dd');$common.preferred_time='11:00 AM-1:00 PM'}
    'order-service'{$common.product="Product $round";$common.quantity=$random.Next(1,5);$common.address='New Delhi, India'}
    'payment-services'{$common.amount=$random.Next(499,9999);$common.method='UPI';$common.reference="NX-$($random.Next(10000,99999))"}
    'wishlist'{$common.product_id="NX-DEMO-$round";$common.product_name="Wishlist Product $round";$common.action='added'}
    default{$common.details="$service form submission $round"}
  };$common
}
Invoke-RestMethod "$base/api/rabbitmq/status"|Out-Null
Write-Host "Submitting $FormsPerService form(s) for each of $($Services.Count) service(s): $($Services -join ', ')."
for($round=1;$round-le $FormsPerService;$round++){
  $timer=[Diagnostics.Stopwatch]::StartNew()
  foreach($service in $Services){try{$body=New-Form $service $round|ConvertTo-Json -Depth 8 -Compress;$result=Invoke-RestMethod -Method Post -Uri "$base/api/events/$service" -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($body));if(-not $result.accepted){throw 'Event was not accepted'};$success++}catch{$failed++;Write-Warning "Round $round, $service failed: $($_.Exception.Message)"}}
  $timer.Stop();Write-Host ("Round {0,3}/{1}: accepted={2}, failed={3}" -f $round,$FormsPerService,$success,$failed)
  $remaining=($IntervalSeconds*1000)-$timer.ElapsedMilliseconds;if($remaining-gt 0-and $round-lt $FormsPerService){Start-Sleep -Milliseconds $remaining}
}
Write-Host "Completed: $success accepted forms; $failed failures. Script stopped automatically."
if($failed-gt 0){exit 1}
