"""Añade ?v=<hash del contenido> a los .css, .js y .svg locales que enlaza cada HTML.

Safari guarda estilos y código 4 horas; sin esto, tras publicar, junta la página nueva
con archivos viejos y la landing se queda en blanco. Ejecutar antes de cada rsync.
Uso: python3 scripts/versionar.py brand/kith/landing/index.html brand/kith/marca.html ...
"""
import hashlib, re, sys
from pathlib import Path

REF = re.compile(r'((?:src|href)=")([^"#:?]+\.(?:css|js|svg))(?:\?v=[0-9a-f]+)?(")')

def versionar(html: Path) -> int:
    texto = html.read_text(encoding="utf-8")
    cambios = 0
    def sustituir(m):
        nonlocal cambios
        destino = (html.parent / m.group(2)).resolve()
        if not destino.is_file():
            print(f"  aviso: no existe {m.group(2)} (en {html})", file=sys.stderr)
            return m.group(0)
        cambios += 1
        h = hashlib.sha256(destino.read_bytes()).hexdigest()[:10]
        return f"{m.group(1)}{m.group(2)}?v={h}{m.group(3)}"
    nuevo = REF.sub(sustituir, texto)
    if nuevo != texto:
        html.write_text(nuevo, encoding="utf-8")
    return cambios

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Uso: python3 scripts/versionar.py <archivo.html> [...]")
    for ruta in sys.argv[1:]:
        print(f"{ruta}: {versionar(Path(ruta))} enlaces versionados")
