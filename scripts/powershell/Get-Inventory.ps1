param(
    [Parameter(Mandatory)]
    [string]$LinuxAdmin,

    [string[]]$LinuxHosts = @('10.0.2.5'),

    [string]$OutFile = 'inventory.csv'
)
$ErrorActionPreference = 'Stop'
$columns = 'hostname', 'os', 'cpu', 'logical_cpus', 'ram_gb', 'disk_gb', 'collected_at'


function ConvertTo-Gb($bytes) {
    ($bytes / 1GB).ToString('0.0', [Globalization.CultureInfo]::InvariantCulture)
}

$os = Get-CimInstance Win32_OperatingSystem
$cpu = @(Get-CimInstance Win32_Processor)
$computer = Get-CimInstance Win32_ComputerSystem
$disks = Get-CimInstance Win32_DiskDrive | Where-Object InterfaceType -ne 'USB'  

$rows = @([pscustomobject]@{
    hostname     = $env:COMPUTERNAME
    os           = "$($os.Caption) $($os.Version)"
    cpu          = $cpu[0].Name.Trim()
    logical_cpus = $computer.NumberOfLogicalProcessors
    ram_gb       = ConvertTo-Gb $computer.TotalPhysicalMemory
    disk_gb      = ConvertTo-Gb ($disks | Measure-Object Size -Sum).Sum
    collected_at = Get-Date -Format 'yyyy-MM-dd HH:mm'
})

foreach ($linux in $LinuxHosts) {
    $line = ssh "$LinuxAdmin@$linux" clinic-inventory
    if ($LASTEXITCODE -ne 0) { throw "No answer from $linux" }
    $rows += $line | ConvertFrom-Csv -Header $columns
}

$rows | Export-Csv -Path $OutFile -NoTypeInformation -Encoding UTF8
$rows | Format-Table -AutoSize
Write-Host "Saved $($rows.Count) machines to $OutFile"
