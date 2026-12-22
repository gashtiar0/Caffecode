# Prepares and starts the cafe server. Messages are ASCII because the Windows console cannot show Kurdish well.
$ErrorActionPreference = 'Stop'
$port = 8000

function Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }
function Run { & $args[0] $args[1..($args.Count - 1)]; if ($LASTEXITCODE -ne 0) { throw "Failed: $args" } }

try {
    Set-Location (Join-Path $PSScriptRoot 'qr_menu_backend')

    Step '1/6 PHP'
    # First in the list, so an older PHP (for example from XAMPP) is not used by mistake
    $env:Path = "$HOME\.config\herd-lite\bin;$env:Path"
    if (-not (Get-Command php -ErrorAction SilentlyContinue) -or -not (Get-Command composer -ErrorAction SilentlyContinue)) {
        throw 'PHP or Composer is not installed.'
    }
    $php = (Get-Command php -CommandType Application | Select-Object -First 1).Source
    Write-Host $php
    Run php -r 'if (PHP_VERSION_ID < 80300) { echo PHP_VERSION, PHP_EOL; exit(1); }'

    Step '2/6 Laravel packages'
    Run composer install --no-interaction --ignore-platform-req=ext-gd

    Step '3/6 Network address'
    $configs = @(Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.IPv4Address -and $_.NetAdapter.Status -eq 'Up' })
    $real = @($configs | Where-Object { $_.NetAdapter.HardwareInterface })
    if ($real.Count -gt 0) { $configs = $real }
    if ($configs.Count -eq 0) { throw 'No network. Connect this computer to WiFi.' }
    $ip = @($configs[0].IPv4Address)[0].IPAddress
    $url = "http://${ip}:$port"
    Write-Host $url

    Step '4/6 Settings and database'
    if (-not (Test-Path .env)) { Copy-Item .env.example .env }
    Run php artisan config:clear
    Run php artisan cafe:env $url
    Run php artisan migrate --force
    Run php artisan cafe:ready

    Step '5/6 Firewall'
    # Phones on the same WiFi may reach port 8000 only. Windows asks for permission once.
    # A "Block" rule for php.exe (made when its firewall question was cancelled) would override this, so it is disabled.
    $name = "Cafe server $port"
    $blocked = @(Get-NetFirewallApplicationFilter | Where-Object { $_.Program -ieq $php } | Get-NetFirewallRule |
        Where-Object { $_.Direction -eq 'Inbound' -and $_.Action -eq 'Block' -and $_.Enabled -eq 'True' })
    if ($blocked.Count -gt 0 -or -not (Get-NetFirewallRule -DisplayName $name -ErrorAction SilentlyContinue)) {
        $safePhp = $php.Replace("'", "''")
        $script = @"
if (-not (Get-NetFirewallRule -DisplayName '$name' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName '$name' -Direction Inbound -Protocol TCP -LocalPort $port -RemoteAddress LocalSubnet -Action Allow
}
Get-NetFirewallApplicationFilter | Where-Object { `$_.Program -ieq '$safePhp' } | Get-NetFirewallRule |
    Where-Object { `$_.Direction -eq 'Inbound' -and `$_.Action -eq 'Block' } | Disable-NetFirewallRule
"@
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($script))
        try {
            Start-Process powershell -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList "-NoProfile -EncodedCommand $encoded"
        } catch {
            Write-Host 'Firewall permission was refused. Phones may not be able to connect.' -ForegroundColor Yellow
        }
    }

    Step '6/6 Server'
    # Close an older copy of this server, otherwise the port is busy
    foreach ($id in @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique)) {
        $process = Get-Process -Id $id -ErrorAction SilentlyContinue
        if ($process -and $process.ProcessName -eq 'php') { Stop-Process -Id $id -Force; Start-Sleep 1 }
        elseif ($process) { throw "Port $port is used by $($process.ProcessName). Close it first." }
    }

    Write-Host "`nPhone / QR address : $url" -ForegroundColor Green
    Write-Host "Emulator address   : http://10.0.2.2:$port" -ForegroundColor Green
    Write-Host "Keep this window open. Ctrl+C stops the server.`n"
    if (-not $env:CI) { Start-Job { Start-Sleep 4; Start-Process $args[0] } -ArgumentList $url | Out-Null }
    php artisan serve --host=0.0.0.0 --port=$port --tries=1
}
catch {
    Write-Host "`nERROR: $_" -ForegroundColor Red
    exit 1
}
