[CmdletBinding()]
param([string]$RabbitMqUrl='http://localhost:15672',[string]$Username='admin',[string]$Password=$env:RABBITMQ_DEFAULT_PASS)
$ErrorActionPreference='Stop'
if([string]::IsNullOrWhiteSpace($Password)){$envFile=Join-Path (Split-Path $PSScriptRoot -Parent) '.env';if(Test-Path $envFile){$line=Get-Content $envFile|Where-Object{$_ -like 'RABBITMQ_DEFAULT_PASS=*'}|Select-Object -First 1;if($line){$Password=($line -split '=',2)[1]}}}
if([string]::IsNullOrWhiteSpace($Password)){throw 'RabbitMQ password was not supplied.'}
$token=[Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${Username}:${Password}"));$headers=@{Authorization="Basic $token"};$base=$RabbitMqUrl.TrimEnd('/')
function Api([string]$method,[string]$path,[object]$body){$p=@{Method=$method;Uri="$base/api/$path";Headers=$headers;ContentType='application/json'};if($null-ne $body){$p.Body=$body|ConvertTo-Json -Depth 10 -Compress};Invoke-RestMethod @p}
Api Put 'exchanges/%2F/services.dead-letter' @{type='direct';durable=$true;auto_delete=$false;internal=$false;arguments=@{}}|Out-Null
$response=Api Get 'queues/%2F' $null
$queues=@($response.name|Where-Object{$_ -match '^[a-z0-9][a-z0-9-]*\.queue$'}|Sort-Object -Unique)
foreach($queue in $queues){$key=$queue.Substring(0,$queue.Length-6);$dlq="$key.dlq";$encoded=[Uri]::EscapeDataString($dlq);Api Put "queues/%2F/$encoded" @{durable=$true;auto_delete=$false;arguments=@{}}|Out-Null;Api Post "bindings/%2F/e/services.dead-letter/q/$encoded" @{routing_key=$key;arguments=@{}}|Out-Null;Write-Host "DLQ ready: $dlq"}
Api Put 'policies/%2F/service-queue-guardrails' @{pattern='^[a-z0-9][a-z0-9-]*\.queue$';priority=10;'apply-to'='queues';definition=@{'message-ttl'=86400000;'max-length'=100000;'max-length-bytes'=1073741824;overflow='reject-publish-dlx';'dead-letter-exchange'='services.dead-letter'}}|Out-Null
Api Put 'policies/%2F/service-dlq-retention' @{pattern='^[a-z0-9][a-z0-9-]*\.dlq$';priority=5;'apply-to'='queues';definition=@{'message-ttl'=604800000;'max-length'=10000;'max-length-bytes'=268435456;overflow='drop-head'}}|Out-Null
$policy=Api Get 'policies/%2F/service-queue-guardrails' $null;$all=Api Get 'queues/%2F' $null;$mainCount=@($all.name|Where-Object{$_ -match '\.queue$'}).Count;$dlqCount=@($all.name|Where-Object{$_ -match '\.dlq$'}).Count
Write-Host '';Write-Host 'Production queue guardrails applied.';Write-Host "Main queues: $mainCount";Write-Host "Dead-letter queues: $dlqCount";Write-Host "Main policy: $($policy.name)";Write-Host 'Main queues: TTL 24 hours; maximum 100,000 messages / 1 GiB; rejected overflow routes to DLQ.';Write-Host 'DLQs: retention 7 days; maximum 10,000 messages / 256 MiB.'
