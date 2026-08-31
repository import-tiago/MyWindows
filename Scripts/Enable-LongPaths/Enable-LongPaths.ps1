# Enable-LongPaths.ps1
# Habilita suporte a caminhos longos no Windows.
# Execute este script como Administrador.

$ErrorActionPreference = "Stop"

$RegistryPath = "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem"
$ValueName = "LongPathsEnabled"

Write-Host "Verificando privilegios administrativos..."

$CurrentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$Principal = New-Object Security.Principal.WindowsPrincipal($CurrentUser)
$IsAdmin = $Principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $IsAdmin) {
    Write-Host ""
    Write-Host "ERRO: este script precisa ser executado como Administrador." -ForegroundColor Red
    Write-Host "Abra o PowerShell com 'Run as administrator' e execute novamente."
    exit 1
}

try {
    $CurrentValue = Get-ItemPropertyValue `
        -Path $RegistryPath `
        -Name $ValueName `
        -ErrorAction SilentlyContinue

    if ($CurrentValue -eq 1) {
        Write-Host ""
        Write-Host "Caminhos longos ja estao habilitados." -ForegroundColor Green
        Write-Host "LongPathsEnabled = 1"
        exit 0
    }

    Write-Host "Habilitando suporte a caminhos longos..."

    Set-ItemProperty `
        -Path $RegistryPath `
        -Name $ValueName `
        -Type DWord `
        -Value 1

    $CurrentValue = Get-ItemPropertyValue `
        -Path $RegistryPath `
        -Name $ValueName

    if ($CurrentValue -eq 1) {
        Write-Host ""
        Write-Host "Caminhos longos habilitados com sucesso." -ForegroundColor Green
        Write-Host "LongPathsEnabled = 1"
        Write-Host ""
        Write-Host "Recomenda-se reiniciar o computador."
    }
    else {
        throw "Nao foi possivel confirmar a alteracao no Registro."
    }
}
catch {
    Write-Host ""
    Write-Host "ERRO ao habilitar caminhos longos:" -ForegroundColor Red
    Write-Host $_.Exception.Message
    exit 1
}