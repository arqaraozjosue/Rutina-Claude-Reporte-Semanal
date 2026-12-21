#!/usr/bin/env bash
# Empaqueta la skill pagos-obra en dist/pagos-obra.skill (zip con la carpeta pagos-obra/),
# listo para subir en claude.ai → Configuración → Capacidades → Skills.
# Antes valida lo que claude.ai rechaza: descripción con < o >, o de más de 1024 caracteres.
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
SKILL="$RAIZ/.claude/skills/pagos-obra"
SALIDA="$RAIZ/dist/pagos-obra.skill"

python3 - "$SKILL/SKILL.md" <<'PY'
import re, sys
s = open(sys.argv[1], encoding="utf-8").read()
partes = s.split("---")
if not s.startswith("---") or len(partes) < 3:
    sys.exit("SKILL.md: falta el encabezado YAML entre ---")
fm = partes[1]
nombre = re.search(r"^name:\s*(.+)$", fm, re.M)
desc = re.search(r"^description:\s*(.+)$", fm, re.M)
if not nombre or nombre.group(1).strip().strip("\"'") != "pagos-obra":
    sys.exit("SKILL.md: el name tiene que ser pagos-obra")
if not desc:
    sys.exit("SKILL.md: falta la description")
d = desc.group(1).strip().strip("\"'")
if re.search(r"[<>]", d):
    sys.exit("SKILL.md: la description no puede tener < ni > (claude.ai la rechaza)")
if len(d) > 1024:
    sys.exit(f"SKILL.md: la description tiene {len(d)} caracteres (máximo 1024)")
print(f"SKILL.md OK ({len(d)} caracteres de descripción)")
PY

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -r "$SKILL" "$TMP/pagos-obra"
find "$TMP" -name "__pycache__" -type d -prune -exec rm -rf {} +
mkdir -p "$(dirname "$SALIDA")"
rm -f "$SALIDA"
(cd "$TMP" && zip -qr "$SALIDA" pagos-obra)
echo "Listo: $SALIDA"
