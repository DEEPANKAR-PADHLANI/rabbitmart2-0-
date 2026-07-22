[CmdletBinding()]
param(
  [string]$ZabbixUrl="http://localhost:8082",
  [string]$Username="Admin",
  [string]$Password="zabbix",
  [string]$DashboardName="RabbitMQ Service Monitoring",
  [switch]$Continuous,
  [ValidateRange(15,3600)][int]$IntervalSeconds=60
)
$ErrorActionPreference="Stop";$api="$($ZabbixUrl.TrimEnd('/'))/api_jsonrpc.php";$script:id=0;$script:headers=@{}
function Call-Zabbix([string]$method,[object]$params){$script:id++;$body=@{jsonrpc="2.0";method=$method;params=$params;id=$script:id}|ConvertTo-Json -Depth 30;$r=Invoke-RestMethod -Method Post -Uri $api -Headers $script:headers -ContentType "application/json" -Body $body;if($r.error){throw ($r.error|ConvertTo-Json -Compress)};$r.result}
function Friendly-Name([string]$queue){$text=$queue.Substring(0,$queue.Length-6)-replace '-',' ';(Get-Culture).TextInfo.ToTitleCase($text)}
function Sync-Dashboard{
  $hosts=@(Call-Zabbix "host.get" @{output=@("hostid","host");filter=@{host=@("rabbitmq")}});if($hosts.Count-eq 0){throw "Zabbix host 'rabbitmq' was not found."};$hostId=$hosts[0].hostid
  $masters=@(Call-Zabbix "item.get" @{output=@("itemid","key_");hostids=@($hostId);filter=@{key_=@("rabbitmq.get_queues")}});if($masters.Count){try{Call-Zabbix "task.create" @{type=6;request=@{itemid=$masters[0].itemid}}|Out-Null;Start-Sleep 8}catch{Write-Warning "Immediate queue check could not be requested: $_"}}
  $items=@(Call-Zabbix "item.get" @{output=@("itemid","name","key_");hostids=@($hostId);search=@{key_="rabbitmq.queue.messages_ready"};sortfield="name"})
  $ready=@($items|Where-Object{$_.key_ -match '^rabbitmq\.queue\.messages_ready\["//(.+\.queue)"\]$'}|ForEach-Object{[pscustomobject]@{ItemId=$_.itemid;Queue=([regex]::Match($_.key_,'^rabbitmq\.queue\.messages_ready\["//(.+\.queue)"\]$')).Groups[1].Value}}|Sort-Object Queue)
  if($ready.Count-eq 0){throw "No discovered RabbitMQ service queue items were found."}
  $widgets=@();for($i=0;$i-lt $ready.Count;$i++){$entry=$ready[$i];$widgets+=@{type="item";name=(Friendly-Name $entry.Queue);x=($i%4)*18;y=[math]::Floor($i/4)*3;width=18;height=3;fields=@(@{type=4;name="itemid.0";value=$entry.ItemId},@{type=0;name="stow.0";value="1"},@{type=0;name="stow.1";value="2"},@{type=0;name="value_size";value="28"},@{type=0;name="decimal_size";value="24"},@{type=0;name="units_stow";value="0"})}}
  $pages=@(@{name="Automatically discovered queues";display_period=0;widgets=$widgets});$existing=@(Call-Zabbix "dashboard.get" @{output=@("dashboardid","name");filter=@{name=@($DashboardName)}})
  if($existing.Count){$dashboardId=$existing[0].dashboardid;Call-Zabbix "dashboard.update" @{dashboardid=$dashboardId;name=$DashboardName;private=0;pages=$pages}|Out-Null}else{$created=Call-Zabbix "dashboard.create" @{name=$DashboardName;private=0;pages=$pages};$dashboardId=$created.dashboardids[0]}
  Write-Host "Dashboard synchronized: $($ready.Count) queue widget(s), dashboard id $dashboardId."
}
$login=Call-Zabbix "user.login" @{username=$Username;password=$Password};$script:headers=@{Authorization="Bearer $login"}
do{Sync-Dashboard;if($Continuous){Write-Host "Rescanning Zabbix in $IntervalSeconds second(s). Press Ctrl+C to stop.";Start-Sleep $IntervalSeconds}}while($Continuous)
