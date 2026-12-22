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
  if [[ -e $dest || -L $dest ]]; then
    echo "Ya existe ~/$dest. Usa el actualizador de la aplicación." >&2
    exit 1
  fi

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
  tmp=$(mktemp .agentes-local.XXXXXXXX)
  trap 'rm -f "$tmp"' EXIT
  echo "Descargando $name..."
  curl -fsSL "https://github.com/$repo/releases/download/$tag/$name" -o "$tmp"
  echo "$sha  $tmp" | sha256sum -c -
  chmod 700 "$tmp"
  ln -T "$tmp" "$dest"
  echo "Agentes Local $tag instalado. Para abrirlo, ejecuta ~/$dest"
)
