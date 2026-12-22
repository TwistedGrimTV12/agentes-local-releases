# Agentes Local

Instala la última versión estable con un comando o [descarga el instalador manualmente](https://github.com/TwistedGrimTV12/agentes-local-releases/releases/latest).

Ambos comandos ejecutan un script de este repositorio y comprueban el SHA-256 del instalador con el valor publicado por GitHub. Puedes revisar los scripts antes de ejecutarlos.

## Windows x64

Abre PowerShell como usuario normal y pega este comando.

```powershell
irm https://raw.githubusercontent.com/TwistedGrimTV12/agentes-local-releases/main/install.ps1 | iex
```

El [script de Windows](install.ps1) instala la aplicación para tu usuario en modo silencioso. Abre **Agentes Local** desde el menú Inicio.

## Linux x86-64

Necesitas Bash, curl, Python 3 y las utilidades de GNU coreutils. Ejecuta en una terminal sin sudo.

```bash
curl -fsSL https://raw.githubusercontent.com/TwistedGrimTV12/agentes-local-releases/main/install.sh | bash
```

Busca **Agentes Local** en el menú de aplicaciones. Si ya tienes la última versión en `~/agentes-local.AppImage`, repite el comando para añadir el acceso y su icono. El [script de Linux](install.sh) conserva el archivo existente y verifica su SHA-256 antes de extraer el icono. También puedes abrir la app desde la terminal.

```bash
~/agentes-local.AppImage
```

Si tu distribución no admite AppImage con FUSE, prueba `~/agentes-local.AppImage --appimage-extract-and-run`.
