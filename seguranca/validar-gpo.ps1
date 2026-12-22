[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('joao.ti','maria.ti','pedro.adm','ana.adm','carlos.fin','julia.fin')]
    [string]$ExpectedUser,
    [switch]$Baseline
)
$ErrorActionPreference = 'Stop'
$fqdn = 'dc1.lab.test'
$wall = "\\$fqdn\NETLOGON\sambalab-wallpaper.jpg"
$explorer = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'
$system = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
$script:failures = 0
$script:total = 0
function Test-Step {
    param([string]$Name, [scriptblock]$Check)
    $script:total++
    if (& $Check) {
        Write-Output "[OK] $Name"
    } else {
        $script:failures++
        Write-Output "[FALHA] $Name"
    }
}
function Get-Valor {
    param([string]$Path, [string]$Name)
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    return (Get-ItemProperty -LiteralPath $Path).$Name
}
Test-Step "Sessao LAB\$ExpectedUser" {
    [System.Security.Principal.WindowsIdentity]::GetCurrent().Name -eq "LAB\$ExpectedUser"
}
if ($script:failures -gt 0) {
    Write-Output 'Sessao incorreta; entre com o funcionario correto.'
    exit 1
}
$financeiro = (-not $Baseline) -and ($ExpectedUser -like '*.fin')
$administrativo = (-not $Baseline) -and ($ExpectedUser -like '*.adm')
Test-Step "Bloqueio do Painel de Controle esperado: $financeiro" {
    ((Get-Valor $explorer 'NoControlPanel') -eq 1) -eq $financeiro
}
Test-Step "Wallpaper corporativo esperado: $administrativo" {
    ((Get-Valor $system 'Wallpaper') -eq $wall) -eq $administrativo
}
if ($administrativo) {
    Test-Step 'Estilo do wallpaper (Stretch)' { (Get-Valor $system 'WallpaperStyle') -eq '2' }
    Test-Step 'Arquivo corporativo acessivel via NETLOGON' { Test-Path -LiteralPath $wall -PathType Leaf }
}
& gpresult.exe /scope user /r
Test-Step 'Consulta RSoP executada' { $LASTEXITCODE -eq 0 }
Write-Output "Testes: $script:total | Falhas: $script:failures"
Write-Output 'Confira tambem a lista Applied Group Policy Objects e o comportamento visual.'
if ($script:failures -gt 0) { exit 1 }
exit 0
