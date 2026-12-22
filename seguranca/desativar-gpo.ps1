$ErrorActionPreference = 'Stop'
$domain = 'lab.test'
$fqdn = 'dc1.lab.test'
$ctx = @{ Domain = $domain; Server = $fqdn }
$usuario = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
if ($usuario -ne 'LAB\Administrator') { throw 'Use a sessao LAB\Administrator.' }
Import-Module GroupPolicy
$politicas = @(
    @{ Name = 'GPO_FINANCEIRO_RESTRICOES'; OU = 'OU=Financeiro,DC=lab,DC=test' },
    @{ Name = 'GPO_ADMINISTRATIVO_WALLPAPER'; OU = 'OU=Administrativo,DC=lab,DC=test' }
)
foreach ($p in $politicas) {
    $gpo = @(Get-GPO -All @ctx | Where-Object DisplayName -eq $p.Name)
    if ($gpo.Count -gt 1) { throw "Nome duplicado: $($p.Name)" }
    if ($gpo.Count -eq 0) { continue }
    $link = @((Get-GPInheritance -Target $p.OU @ctx).GpoLinks | Where-Object { $_.GpoId -eq $gpo[0].Id })
    if ($link.Count -gt 0) {
        $null = Set-GPLink -Guid $gpo[0].Id -Target $p.OU -LinkEnabled No @ctx
        Write-Output "[OK] Vinculo desabilitado: $($p.Name)"
    }
}
Write-Output 'Em cada usuario afetado: gpupdate /target:user /force; sair e entrar; conferir o resultado.'
