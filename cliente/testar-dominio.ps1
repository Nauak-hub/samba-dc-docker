# Executar no Windows PowerShell 5.1, dentro da VM CLIENTE01.
# PreJoin: antes do ingresso; Machine: administrador local apos ingresso;
# User: sessao normal do funcionario (sem elevar o PowerShell).
[CmdletBinding()]
param(
    [ValidateSet('PreJoin','Machine','User')]
    [string]$Mode = 'PreJoin',
    [string]$ExpectedUser = 'joao.ti'
)
$ErrorActionPreference = 'Stop'
$dc = '10.55.0.10'
$domain = 'lab.test'
$fqdn = 'dc1.lab.test'
$script:failures = 0
$script:total = 0
function Test-Step {
    param([string]$Name, [scriptblock]$Check)
    $script:total++
    try {
        if (-not (& $Check)) { throw 'Resultado diferente do esperado' }
        Write-Output "[OK] $Name"
    } catch {
        $script:failures++
        Write-Output "[FALHA] ${Name}: $($_.Exception.Message)"
    }
}
Write-Output "=== Etapa 05: $Mode ==="
Write-Output "Computador: $env:COMPUTERNAME | Data: $(Get-Date -Format s)"
if ($Mode -eq 'PreJoin' -or $Mode -eq 'Machine') {
    Test-Step 'IP estatico 10.55.0.20/24' {
        [bool](Get-NetIPAddress -AddressFamily IPv4 -IPAddress '10.55.0.20' | Where-Object PrefixLength -eq 24)
    }
    Test-Step 'Gateway 10.55.0.1' {
        $nic = Get-NetIPAddress -AddressFamily IPv4 -IPAddress '10.55.0.20'
        [bool](Get-NetRoute -InterfaceIndex $nic.InterfaceIndex -DestinationPrefix '0.0.0.0/0' | Where-Object NextHop -eq '10.55.0.1')
    }
    Test-Step 'DNS IPv4 exclusivo do DC no adaptador' {
        $nic = Get-NetIPAddress -AddressFamily IPv4 -IPAddress '10.55.0.20'
        $dns = @((Get-DnsClientServerAddress -InterfaceIndex $nic.InterfaceIndex -AddressFamily IPv4).ServerAddresses)
        $dns.Count -eq 1 -and $dns[0] -eq $dc
    }
    Test-Step 'Registro A do DC pelo DNS padrao' {
        [bool](Resolve-DnsName $fqdn -Type A -DnsOnly -NoHostsFile | Where-Object IPAddress -eq $dc)
    }
    Test-Step 'Registro SRV LDAP' {
        [bool](Resolve-DnsName "_ldap._tcp.dc._msdcs.$domain" -Type SRV -DnsOnly | Where-Object { $_.Port -eq 389 -and $_.NameTarget.TrimEnd('.') -eq $fqdn })
    }
    Test-Step 'Registro SRV Kerberos' {
        [bool](Resolve-DnsName "_kerberos._tcp.$domain" -Type SRV -DnsOnly | Where-Object { $_.Port -eq 88 -and $_.NameTarget.TrimEnd('.') -eq $fqdn })
    }
    # Portas TCP basicas; nao substituem um teste funcional de cada protocolo.
    foreach ($port in 53,88,135,389,445,464) {
        Test-Step "TCP $port" { Test-NetConnection $dc -Port $port -InformationLevel Quiet -WarningAction SilentlyContinue }
    }
    Test-Step 'Localizacao do controlador' {
        $null = & nltest.exe "/dsgetdc:$domain" /force
        $LASTEXITCODE -eq 0
    }
}
if ($Mode -eq 'Machine') {
    Test-Step 'Nome CLIENTE01' { $env:COMPUTERNAME -eq 'CLIENTE01' }
    Test-Step 'Computador membro do dominio' {
        $cs = Get-CimInstance Win32_ComputerSystem
        $cs.PartOfDomain -and $cs.Domain -eq $domain
    }
    Test-Step 'Canal seguro com o dominio' { Test-ComputerSecureChannel -ErrorAction Stop }
}
if ($Mode -eq 'User') {
    # Nao elevar: o teste deve verificar a identidade da sessao do funcionario.
    Test-Step "Sessao LAB\$ExpectedUser" {
        [System.Security.Principal.WindowsIdentity]::GetCurrent().Name -eq "LAB\$ExpectedUser"
    }
    foreach ($share in 'NETLOGON','SYSVOL') {
        Test-Step "Leitura de $share" {
            $null = Get-ChildItem -LiteralPath "\\$fqdn\$share" -ErrorAction Stop
            $true
        }
    }
    Test-Step 'Ticket de servico CIFS' {
        $out = & klist.exe get "cifs/$fqdn" 2>&1
        $LASTEXITCODE -eq 0
    }
    Test-Step 'Ticket CIFS presente no cache' {
        $out = & klist.exe 2>&1
        ($LASTEXITCODE -eq 0) -and (($out -join "`n") -match 'cifs/dc1\.lab\.test')
    }
}
Write-Output "Testes: $script:total | Falhas: $script:failures"
if ($script:failures -gt 0) { exit 1 }
exit 0
