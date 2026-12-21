# ZH Construcciones — contexto para Claude Code

- Responder en español rioplatense. Montos en pesos argentinos.
- Dirigirse al usuario como "Arquitecto".
- Pagos de mano de obra: skill `.claude/skills/pagos-obra` (Google Sheets "Control de Obras - Pagos Mano de Obra" es la fuente principal).
- **Este repo es la única fuente de la skill `pagos-obra`.** Todo cambio a la skill (formato de boletas o recibos, pasos, obras nuevas en `config/obras.json`) se hace acá, en una rama y con PR; nunca solo en un chat ni en un .skill suelto.
  - Antes de abrir el PR: `scripts/probar_skill.sh` (genera una boleta y un recibo de ejemplo y verifica marca, dos copias, observaciones y centrado) y `scripts/empaquetar_skill.sh` (valida la descripción: sin `<` ni `>`, máximo 1024 caracteres).
  - Al fusionar en main, GitHub Actions publica la skill en https://github.com/arqaraozjosue/Rutina-Claude-Reporte-Semanal/releases/download/skill-pagos-obra/pagos-obra.skill. Recordale al usuario que la instale en claude.ai → Configuración → Capacidades → Skills, para que la usen también los chats que no trabajan sobre este repo.
- Workspace de Notion (tablero de gestión): IDs de bases, propiedades, páginas y pendientes en `docs/notion-workspace.md`.
- No borrar las bases originales de Notion. Confirmar con el usuario antes de cambios masivos o destructivos.
