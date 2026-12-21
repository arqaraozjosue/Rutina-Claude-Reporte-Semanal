#!/usr/bin/env bash
# Prueba rápida de la skill pagos-obra: genera una boleta semanal y un recibo de ejemplo
# con los scripts actuales y verifica que salgan PDF de una página con el nombre esperado.
# Uso: scripts/probar_skill.sh [carpeta_salida]   (por defecto, una carpeta temporal)
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
S="$RAIZ/.claude/skills/pagos-obra/scripts"
EJ="$RAIZ/scripts/ejemplos"
OUT="${1:-$(mktemp -d)}"
mkdir -p "$OUT"

nb=$(python3 -I "$S/generar_planilla_zh.py" "$EJ/boleta.json" "$OUT/boleta.pdf")
nr=$(python3 -I "$S/generar_recibo_zh.py" "$EJ/recibo.json" "$OUT/recibo.pdf")
[ "$nb" = "Pagos 20-11-26 Galpon Yanussi. Monto \$1.370.000.pdf" ] || { echo "Nombre de boleta inesperado: $nb"; exit 1; }
[ "$nr" = "PAGO VIERNES 20.11.2026 (1.200.000) ALBAÑIL - Galpon Yanussi.pdf" ] || { echo "Nombre de recibo inesperado: $nr"; exit 1; }

python3 - "$OUT/boleta.pdf" "$OUT/recibo.pdf" <<'PY'
import sys
from pypdf import PdfReader
for p in sys.argv[1:]:
    r = PdfReader(p)
    assert len(r.pages) == 1, f"{p}: tiene {len(r.pages)} páginas"
    texto = r.pages[0].extract_text()
    assert "ZH" in texto and "CONSTRUCCIONES" in texto, f"{p}: falta la marca ZH Construcciones"
    if p.endswith("recibo.pdf"):
        assert texto.count("RECIBO") >= 2, "recibo: tienen que salir las dos copias"
        assert "OBSERVACIONES" in texto, "recibo: falta el bloque de observaciones"
print("Boleta y recibo OK")
PY

# El recibo tiene que quedar centrado: mismo margen arriba y abajo en cada mitad
python3 - "$S" "$EJ/recibo.json" <<'PY'
import io, json, sys
sys.path.insert(0, sys.argv[1])
import generar_recibo_zh as g
from reportlab.pdfgen import canvas
d = json.load(open(sys.argv[2], encoding="utf-8"))
reg, bold = g.cargar_fuentes()
alto = g.copia(canvas.Canvas(io.BytesIO(), pagesize=g.A4), g.H, d, reg, bold, "")
margen = (g.H / 2 - alto) / 2
assert margen >= 14, f"recibo: la copia no entra en media hoja (margen {margen:.1f} pt)"
print(f"Recibo centrado OK: margen {margen / 72 * 25.4:.1f} mm arriba y abajo en cada mitad, corte a 148,5 mm")
PY
echo "PDF de prueba en: $OUT"
