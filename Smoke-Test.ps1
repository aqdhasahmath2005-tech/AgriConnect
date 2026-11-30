# Run after starting all five apps. Creates distinct demo records in the configured databases.
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$config=Get-Content .\AgriConnect.Mvc\appsettings.json -Raw | ConvertFrom-Json
function Call($service,$path,$method,$role,$email,$body=$null) {
 $h=@{'X-Internal-Key'=$config.InternalApiKey;'X-Actor'=$email;'X-Role'=$role}
 $args=@{Uri=($config.Services.$service+'/'+$path);Method=$method;Headers=$h;ContentType='application/json'}
 if($null -ne $body){$args.Body=($body|ConvertTo-Json -Depth 5)}
 Invoke-RestMethod @args
}
foreach($port in 5101,5102,5103,5104){Invoke-RestMethod "http://localhost:$port/health"|Out-Null}
$f='farmer@agriconnect.local';$s='supplier@agriconnect.local';$o='officer@agriconnect.local';$a='admin@agriconnect.local'
$login=Call Admin login Post Guest anonymous @{email=$f;password='Demo@1234'}
if($login.role -ne 'Farmer'){throw 'Login failed'}
$item='Test fertilizer '+([Guid]::NewGuid().ToString('N').Substring(0,8));$date=(Get-Date).AddDays(7).ToString('yyyy-MM-dd')
$req=Call Farmer requests Post Farmer $f @{item=$item;quantity=10;location='Test farm';region='Ampara';preferredDate=$date}
if($req.assignedOfficer -ne $o){throw 'Officer assignment failed'}
$visible=Call Farmer requests Get Supplier $s
if(-not ($visible|Where-Object id -eq $req.id)){throw 'Regional inbox failed'}
Call Supplier inventory Post Supplier $s @{item=$item;stock=50;price=250}|Out-Null
$q=Call Supplier quotes Post Supplier $s @{requestId=$req.id;stock=50;unitPrice=250;deliveryDate=$date}
Call Officer "decisions/$($req.id)" Post Officer $o @{approved=$true;notes='Smoke test: suitable'}|Out-Null
$order=Call Farmer "requests/$($req.id)/confirm" Post Farmer $f @{quoteId=$q.id}
if($order.status -ne 'Confirmed' -or $order.total -ne 2500){throw 'Order confirmation failed'}
Call Farmer "requests/$($req.id)/delivery" Post Supplier $s @{status='Dispatched'}|Out-Null
$done=Call Farmer "requests/$($req.id)/delivery" Post Supplier $s @{status='Delivered'}
if($done.deliveryStatus -ne 'Delivered'){throw 'Delivery failed'}
$inventory=Call Supplier inventory Get Supplier $s
if(($inventory|Where-Object item -eq $item).stock -ne 40){throw 'Stock reservation failed'}
Call Admin accounts Get Admin $a|Out-Null
Write-Host "PASS: login, request, inventory, quotation, approval, confirmation, stock reservation, delivery and admin read (request #$($req.id))." -ForegroundColor Green

$crop=Call Farmer crops Post Farmer $f @{name='Test rice';quantity=20;price=150;contact='demo-contact'}
$public=Call Farmer crops Get Guest anonymous
if(-not ($public|Where-Object id -eq $crop.id)){throw 'Public marketplace failed'}
if(($public|Where-Object id -eq $crop.id).farmer){throw 'Guest owner email leaked'}
Call Farmer "crops/$($crop.id)" Delete Farmer $f|Out-Null
$other=Call Farmer requests Post Farmer $f @{item=$item;quantity=1;location='Test Colombo';region='Colombo';preferredDate=$date}
if((Call Farmer requests Get Supplier $s)|Where-Object id -eq $other.id){throw 'Cross-district request leaked'}
Write-Host 'PASS: regional routing, officer assignment, public crop access and guest privacy.' -ForegroundColor Green
