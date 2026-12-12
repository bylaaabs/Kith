#!/bin/sh
# Antes de subir una build a TestFlight: comprueba que la URL de Release (ios/Config/Kith.xcconfig)
# resuelve y que /api/salud responde. Si no, la app abre en "Sin conexión con Kith" en todos los iPhone.
# Uso: scripts/comprobar-servidor-release.sh   (sale con 1 si no responde)
set -eu
raiz=$(cd "$(dirname "$0")/.." && pwd)
linea=$(grep '^KITH_SERVER_URL\[config=Release\]' "$raiz/ios/Config/Kith.xcconfig" | tail -1)
# En el xcconfig la URL va escrita "https:/$()/host": se quita el "$()".
url=$(printf '%s' "${linea#*= }" | sed 's/\$()//' | tr -d ' ')
[ -n "$url" ] || { echo "No encuentro KITH_SERVER_URL[config=Release] en Kith.xcconfig" >&2; exit 1; }
echo "Release → $url"
host=$(printf '%s' "$url" | sed -E 's#^https?://([^/:]+).*#\1#')
if ! dig +short "$host" | grep -q .; then
  echo "✗ $host no tiene DNS. Levanta el túnel de Cloudflare en laaabs-2 (docs/despliegue.md §2)." >&2
  exit 1
fi
cuerpo=$(curl -fsS -m 8 "$url/api/salud") || { echo "✗ $url/api/salud no responde." >&2; exit 1; }
case "$cuerpo" in
  *'"ok":true'*) echo "✓ $cuerpo" ;;
  *) echo "✗ Respuesta inesperada: $cuerpo" >&2; exit 1 ;;
esac
