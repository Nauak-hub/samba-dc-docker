[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$domain = 'lab.test'
$fqdn = 'dc1.lab.test'
$ctx = @{ Domain = $domain; Server = $fqdn }
$ouFin = 'OU=Financeiro,DC=lab,DC=test'
$ouAdm = 'OU=Administrativo,DC=lab,DC=test'
$wall = "\\$fqdn\NETLOGON\sambalab-wallpaper.jpg"
$imagem = Join-Path $PSScriptRoot 'assets\sambalab-wallpaper.jpg'
$usuario = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
if ($usuario -ne 'LAB\Administrator') { throw 'Use a sessao LAB\Administrator, nao adminlocal.' }
Import-Module GroupPolicy
function Get-LabGpo {
    param([string]$Name)
    $gpo = @(Get-GPO -All @ctx | Where-Object DisplayName -eq $Name)
    if ($gpo.Count -gt 1) { throw "Nome duplicado: $Name" }
    if ($gpo.Count -eq 0) { return (New-GPO -Name $Name @ctx) }
    return $gpo[0]
}
function Enable-LabLink {
    param($Gpo, [string]$Target)
    $link = @((Get-GPInheritance -Target $Target @ctx).GpoLinks | Where-Object { $_.GpoId -eq $Gpo.Id })
    if ($link.Count -eq 0) {
        $null = New-GPLink -Guid $Gpo.Id -Target $Target -LinkEnabled Yes -Enforced No @ctx
    } else {
        $null = Set-GPLink -Guid $Gpo.Id -Target $Target -LinkEnabled Yes @ctx
    }
}
$null = Get-GPInheritance -Target $ouFin @ctx
$null = Get-GPInheritance -Target $ouAdm @ctx
if (-not (Test-Path -LiteralPath $imagem -PathType Leaf)) { throw 'Imagem local ausente.' }
if (-not (Test-Path -LiteralPath $wall)) {
    Copy-Item -LiteralPath $imagem -Destination $wall
} elseif ((Get-FileHash -LiteralPath $imagem).Hash -ne (Get-FileHash -LiteralPath $wall).Hash) {
    throw 'Ja existe um wallpaper diferente no NETLOGON; revise antes de substituir.'
}
$fin = Get-LabGpo 'GPO_FINANCEIRO_RESTRICOES'
$explorer = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'
$null = Set-GPRegistryValue -Guid $fin.Id -Key $explorer -ValueName NoControlPanel -Type DWord -Value 1 @ctx
Enable-LabLink $fin $ouFin
$adm = Get-LabGpo 'GPO_ADMINISTRATIVO_WALLPAPER'
$system = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System'
$null = Set-GPRegistryValue -Guid $adm.Id -Key $system -ValueName Wallpaper -Type String -Value $wall @ctx
$null = Set-GPRegistryValue -Guid $adm.Id -Key $system -ValueName WallpaperStyle -Type String -Value '2' @ctx
Enable-LabLink $adm $ouAdm
Write-Output '[OK] Duas GPOs configuradas; confirme os vinculos e a aplicacao no cliente.'
Get-GPO -Guid $fin.Id @ctx | Select-Object DisplayName,Id,GpoStatus
Get-GPO -Guid $adm.Id @ctx | Select-Object DisplayName,Id,GpoStatus
