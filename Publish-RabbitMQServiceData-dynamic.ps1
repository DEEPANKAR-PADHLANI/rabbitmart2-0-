[CmdletBinding()]
param(
    [string]$RabbitMqUrl = "http://localhost:15672",
    [string]$Username = "admin",
    [string]$Password = $env:RABBITMQ_DEFAULT_PASS,
    [ValidateRange(1,1000)][int]$MessagesPerService = 1,
    [switch]$Continuous,
    [ValidateRange(1,3600)][int]$IntervalSeconds = 5
)
$ErrorActionPreference="Stop"
$exchange="services.events"
if([string]::IsNullOrWhiteSpace($Password)){
  $envFile=Join-Path (Split-Path $PSScriptRoot -Parent) ".env"
  if(Test-Path $envFile){$line=Get-Content $envFile|Where-Object{$_ -like "RABBITMQ_DEFAULT_PASS=*"}|Select-Object -First 1;if($line){$Password=($line -split "=",2)[1]}}
}
if([string]::IsNullOrWhiteSpace($Password)){throw "RabbitMQ password was not supplied."}
$token=[Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${Username}:${Password}"))
$headers=@{Authorization="Basic $token"}
$base=$RabbitMqUrl.TrimEnd("/")
function Invoke-RabbitApi([string]$Method,[string]$Path,[object]$Body){
  $params=@{Method=$Method;Uri="$base/api/$Path";Headers=$headers;ContentType="application/json"}
  if($null-ne $Body){$params.Body=$Body|ConvertTo-Json -Depth 10 -Compress}
  Invoke-RestMethod @params
}
function Get-ServiceQueues{
  $response=Invoke-RabbitApi Get "queues/%2F" $null
  @($response.name|Where-Object{$_ -match '^[a-z0-9][a-z0-9-]*\.queue$'}|Sort-Object -Unique)
}
function Sync-Binding([string]$queueName){
  $key=$queueName.Substring(0,$queueName.Length-6)
  $encoded=[Uri]::EscapeDataString($queueName)
  Invoke-RabbitApi Post "bindings/%2F/e/$exchange/q/$encoded" @{routing_key=$key;arguments=@{}}|Out-Null
  $key
}
function Publish-Batch{
  Invoke-RabbitApi Put "exchanges/%2F/$exchange" @{type="direct";durable=$true;auto_delete=$false;internal=$false;arguments=@{}}|Out-Null
  $queues=@(Get-ServiceQueues)
  if($queues.Count-eq 0){throw "No queues matching <service>.queue were found."}
  $published=0
  foreach($queue in $queues){
    $key=Sync-Binding $queue
    for($i=1;$i-le $MessagesPerService;$i++){
      $payload=@{event_id=[guid]::NewGuid().ToString();event_type="$key.demo-event";service=$key;queue=$queue;created_at=(Get-Date).ToUniversalTime().ToString("o");source="dynamic-demo-producer";data=@{sample_id=$i;customer_id="CUS-$(Get-Random -Minimum 1000 -Maximum 9999)";reference="REF-$(Get-Random -Minimum 10000 -Maximum 99999)";status="created";amount=Get-Random -Minimum 100 -Maximum 10000;currency="INR"}}|ConvertTo-Json -Depth 8 -Compress
      $request=@{properties=@{delivery_mode=2;content_type="application/json";headers=@{demo=$true;service=$key}};routing_key=$key;payload=$payload;payload_encoding="string"}|ConvertTo-Json -Depth 10 -Compress
      $result=Invoke-RestMethod -Method Post -Uri "$base/api/exchanges/%2F/$exchange/publish" -Headers $headers -ContentType "application/json" -Body $request
      if(-not $result.routed){throw "Message for $queue was not routed."};$published++
    }
    Write-Host ("Published {0,4} -> {1} (routing key: {2})" -f $MessagesPerService,$queue,$key)
  }
  Write-Host "Batch complete: $published messages across $($queues.Count) automatically discovered queues."
}
do{Publish-Batch;if($Continuous){Write-Host "Rescanning in $IntervalSeconds second(s). Press Ctrl+C to stop.";Start-Sleep $IntervalSeconds}}while($Continuous)
