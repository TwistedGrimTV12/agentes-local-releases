#!/usr/bin/env bash
# Instalación por usuario. El bloque evita ejecutar una descarga incompleta.
(
  set -euo pipefail
  if [[ $(uname -sm) != 'Linux x86_64' ]]; then
    echo 'Se requiere Linux x86-64.' >&2
    exit 1
  fi
  cd "$HOME"
  dest=agentes-local.AppImage
  repo=TwistedGrimTV12/agentes-local-releases
  echo 'Buscando la última versión de Agentes Local...'
  asset=$(curl -fsSL "https://api.github.com/repos/$repo/releases/latest" |
    python3 -c '
import json, re, sys
release = json.load(sys.stdin)
name = "agentes-local_" + release["tag_name"].lstrip("v") + "_amd64.AppImage"
for asset in release["assets"]:
    if asset["name"] == name and re.fullmatch("sha256:[0-9a-f]{64}", asset.get("digest") or ""):
        print(asset["digest"][7:], release["tag_name"], name)
        break
else:
    sys.exit("No se encontró un AppImage con SHA-256 para Linux x86-64.")
')
  read -r sha tag name <<< "$asset"
  tmp=$(mktemp -d "$HOME/.agentes-local.XXXXXXXX")
  trap 'rm -rf -- "$tmp"' EXIT
  if [[ -e $dest || -L $dest ]]; then
    echo "Se conserva ~/$dest. Comprobando la versión antes de añadir el acceso..."
    if [[ ! -f $dest || -L $dest || ! -x $dest ]]; then
      echo "Se esperaba un AppImage ejecutable en ~/$dest." >&2
      exit 1
    fi
    cp "$dest" "$tmp/app"
  else
    echo "Descargando $name..."
    curl -fsSL "https://github.com/$repo/releases/download/$tag/$name" -o "$tmp/app"
  fi
  (
    cd "$tmp"
    echo "$sha  app" | sha256sum -c - || {
      echo 'El archivo no coincide con la última versión. Si ya está instalado, actualiza desde la app.' >&2
      exit 1
    }
    chmod 700 app
    ./app --appimage-extract agentes-local.png
  )
  if [[ ! -e $dest ]]; then
    ln -T "$tmp/app" "$dest"
  fi

  data=${XDG_DATA_HOME:-"$HOME/.local/share"}
  [[ $data == /* ]] || data="$HOME/.local/share"
  apps="$data/applications"
  icons="$data/icons/hicolor/512x512/apps"
  mkdir -p "$apps" "$icons"
  id=dev.agentes-local.appimage
  if [[ ! -e $icons/$id.png && ! -L $icons/$id.png ]]; then
    install -m 644 "$tmp/squashfs-root/agentes-local.png" "$icons/$id.png"
  fi
  if [[ ! -e $apps/$id.desktop && ! -L $apps/$id.desktop ]]; then
    python3 - "$HOME/$dest" "$apps/$id.desktop" <<'PYTHON'
import re, sys
# Exec usa comillas dobles y reserva % para los códigos del escritorio.
path = re.sub(r'(["`$\\])', r'\\\1', sys.argv[1]).replace('%', '%%')
path = path.replace('\\', '\\\\').replace('\n', r'\n')
with open(sys.argv[2], 'x', encoding='utf-8') as desktop:
    desktop.write(f"""[Desktop Entry]
Type=Application
Name=Agentes Local
Exec=env "{path}"
Icon=dev.agentes-local.appimage
Terminal=false
Categories=Development;
""")
PYTHON
  fi
  echo "Agentes Local $tag listo. Búscalo en el menú o ejecuta ~/$dest."
)
