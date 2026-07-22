[CmdletBinding()]
param([string]$RabbitMqUrl="http://localhost:15672",[string]$Username="admin",[Parameter(Mandatory=$true)][string]$Password)
$ErrorActionPreference="Stop"
$keys=@(
"order-service","payment-services","contact-services","customer-support",
"delivery-shipping-services","booking-appointment-services","product-catalog",
"user-registration-login","order-tracking","returns-refunds","subscription-services",
"reviews-ratings","live-chat","notifications-email-sms","invoice-billing","wishlist",
"search-service","faq-help-center","profile-management","loyalty-rewards",
"coupon-discount-management","inventory-stock-management")
$token=[Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${Username}:${Password}"))
$headers=@{Authorization="Basic $token"}
$base=$RabbitMqUrl.TrimEnd("/")
function Invoke-RabbitApi([string]$Method,[string]$Path,[object]$Body){
  $params=@{Method=$Method;Uri="$base/api/$Path";Headers=$headers;ContentType="application/json"}
  if($null-ne $Body){$params.Body=$Body|ConvertTo-Json -Depth 8 -Compress}
  Invoke-RestMethod @params
}
Invoke-RabbitApi Put "exchanges/%2F/services.events" @{type="direct";durable=$true;auto_delete=$false;internal=$false;arguments=@{}}|Out-Null
$expected=@()
foreach($key in $keys){
  $name="$key.queue";$expected+=$name;$encoded=[Uri]::EscapeDataString($name)
  Invoke-RabbitApi Put "queues/%2F/$encoded" @{durable=$true;auto_delete=$false;arguments=@{}}|Out-Null
  Invoke-RabbitApi Post "bindings/%2F/e/services.events/q/$encoded" @{routing_key=$key;arguments=@{}}|Out-Null
  Write-Host "Configured $name"
}
$response=Invoke-RabbitApi Get "queues/%2F" $null
$found=@($response.name|Where-Object{$expected-contains $_})
Write-Host "Service queues found: $($found.Count) / $($expected.Count)"
Write-Host "Zabbix queue discovery will add monitoring items automatically."
if($found.Count-ne $expected.Count){throw "Service queue validation failed."}
