# Instalador de Agentes Local para Windows (x64).
# Uso:  irm https://raw.githubusercontent.com/TwistedGrimTV12/agentes-local-releases/main/install.ps1 | iex
#
# Busca la última versión publicada, descarga el instalador NSIS (-setup.exe),
# comprueba su SHA-256 con el que publica GitHub y lo ejecuta para el usuario actual
# (no pide permisos de administrador). Todo va dentro de un bloque para que una
# descarga cortada no ejecute medio script, y no usa `exit` para no cerrar la consola.

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest es muy lento en PS 5.1 con la barra activa
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    if (-not [Environment]::Is64BitOperatingSystem) {
        Write-Host 'Agentes Local solo está disponible para Windows de 64 bits.' -ForegroundColor Red
        return
    }

    $repo = 'TwistedGrimTV12/agentes-local-releases'
    Write-Host 'Buscando la última versión de Agentes Local...'
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'agentes-local-install' }
    $asset = $release.assets | Where-Object { $_.name -like '*_x64-setup.exe' } | Select-Object -First 1
    if (-not $asset) {
        Write-Host "La versión $($release.tag_name) no incluye instalador para Windows." -ForegroundColor Red
        return
    }
    if ($asset.digest -notmatch '^sha256:([0-9a-fA-F]{64})$') {
        Write-Host 'GitHub no publicó el SHA-256 del instalador; no se instalará sin poder comprobarlo.' -ForegroundColor Red
        return
    }
    $expected = $Matches[1].ToLower()

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("agentes-local-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $exe = Join-Path $tmp $asset.name
        Write-Host "Descargando $($asset.name)..."
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $exe -UseBasicParsing

        $actual = (Get-FileHash -Algorithm SHA256 -Path $exe).Hash.ToLower()
        if ($actual -ne $expected) {
            Write-Host "El SHA-256 no coincide (esperado $expected, obtenido $actual). Instalación cancelada." -ForegroundColor Red
            return
        }
        Write-Host 'SHA-256 verificado. Instalando...'

        $p = Start-Process -FilePath $exe -ArgumentList '/S' -Wait -PassThru
        if ($p.ExitCode -ne 0) {
            Write-Host "El instalador terminó con código $($p.ExitCode)." -ForegroundColor Red
            return
        }
        Write-Host "Agentes Local $($release.tag_name) instalado. Ábrelo desde el menú Inicio." -ForegroundColor Green
    }
    finally {
        Remove-Item -Recurse -Force -Path $tmp -ErrorAction SilentlyContinue
    }
}
