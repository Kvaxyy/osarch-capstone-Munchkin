#Requires -RunAsAdministrator
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z][a-z0-9_-]{1,19}$', Options = 'None')]
    [string]$UserName,

    [Parameter(Mandatory)]
    [ValidateSet('doctor', 'nurse', 'lab', 'reception', 'admin')]
    [string]$Role,

    [ValidatePattern('^[\p{L} .-]{1,48}$')]
    [string]$FullName = $UserName,

    [Parameter(Mandatory)]
    [string]$LinuxAdmin,

    [string]$LinuxHost = '10.0.2.5'
)
$ErrorActionPreference = 'Stop'
Import-Module Microsoft.PowerShell.LocalAccounts
$Role = $Role.ToLower()

$group = @{
    doctor    = 'clin-doctors'
    nurse     = 'clin-nurses'
    lab       = 'clin-lab'
    reception = 'clin-reception'
    admin     = 'clin-admin'
}[$Role]
$mark = "clinic:$Role"

Write-Host "--- Windows node $env:COMPUTERNAME"

$account = Get-LocalUser -Name $UserName -ErrorAction SilentlyContinue
if ($account -and $account.Description -ne $mark) {
    throw "$UserName exists but was not created with role $Role. Nothing changed."
}

if (-not (Get-LocalGroup -Name $group -ErrorAction SilentlyContinue)) {
    New-LocalGroup -Name $group -Description "Clinic role: $Role" | Out-Null
    Write-Host "group ${group}: created"
}
if (-not $account) {
    $password = Read-Host "Windows password for $UserName" -AsSecureString
    $account = New-LocalUser -Name $UserName -Password $password -FullName $FullName -Description $mark
    Write-Host "account ${UserName}: created"
} else {
    Write-Host "account ${UserName}: already exists"
}

try { Add-LocalGroupMember -Name $group -Member $account }
catch [Microsoft.PowerShell.Commands.MemberExistsException] { }
try { Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $account }
catch [Microsoft.PowerShell.Commands.MemberExistsException] { }

$folder = "C:\Clinic\Users\$UserName"
New-Item -ItemType Directory -Path $folder -Force | Out-Null
icacls $folder /inheritance:r /grant:r "${UserName}:(OI)(CI)M" '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' | Out-Null
if ($LASTEXITCODE -ne 0) { throw "icacls failed on $folder" }
Write-Host "folder ${folder}: ready"

Write-Host "--- Linux node $LinuxHost"
ssh -t "$LinuxAdmin@$LinuxHost" "sudo /usr/local/sbin/clinic-onboard $UserName $Role '$FullName'"
if ($LASTEXITCODE -ne 0) { throw "Linux part failed. Fix the cause and run the same command again." }

Write-Host "Done: $UserName ($Role) exists on both nodes."
