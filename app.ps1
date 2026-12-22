param([Parameter(Mandatory=$true, Position=0)][string] $InputPath)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Read-Date($value) {
    [datetime]::ParseExact([string]$value, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture)
}
function Invoke-Analysis($data) {
    $list = $data['items']
    $period = $data['within_days']
    if ($list -isnot [array] -or ($period -isnot [int] -and $period -isnot [long]) -or $period -lt 0 -or $period -gt 3650) {
        throw 'Enter items and a whole-day planning period from 0 to 3650'
    }
    $today = Read-Date $data['as_of']
    $limit = $today.AddDays($period)
    $ids = @{}
    $stock = foreach ($item in $list) {
        $id = $item['id']
        $units = $item['units']
        if ($id -isnot [string] -or !$id.Trim() -or $ids.ContainsKey($id) -or
             ($units -isnot [int] -and $units -isnot [long]) -or $units -lt 1) {
            throw 'Enter unique item IDs and positive whole quantities'
        }
        $ids[$id] = $true
        [pscustomobject]@{Id=$id; Date=(Read-Date $item['expires']); Units=$units}
    }
    $stock = @($stock | Where-Object { $null -ne $_ } | Sort-Object Date,Id)
    $expiredUnits = 0L
    foreach ($item in $stock) { if ($item.Date -lt $today) { $expiredUnits += $item.Units } }
    $attention = 0L
    foreach ($item in $stock) { if ($item.Date -le $limit) { $attention += $item.Units } }
    @{
        expired = @($stock | Where-Object { $_.Date -lt $today } | ForEach-Object Id)
        due_soon = @($stock | Where-Object { $_.Date -ge $today -and $_.Date -le $limit } | ForEach-Object Id)
        later = @($stock | Where-Object { $_.Date -gt $limit } | ForEach-Object Id)
        expired_units = $expiredUnits
        attention_units = $attention
    }
}

try {
    $payload = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable -NoEnumerate
    if ($payload -isnot [System.Collections.IDictionary]) { throw 'Input must be a JSON object' }
    Invoke-Analysis $payload | ConvertTo-Json -Depth 30 -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
