#!/bin/bash
# Copia de seguridad diaria de la base de datos motorcorp_db (conserva las 7 mas recientes).
TAREA=BACKUP; source "$(dirname "$0")/comun.sh"; verificar
ARCHIVO="$MANT/backups/${BD}_$(date '+%Y-%m-%d_%H%M').dump"
log INFO "Inicio de la copia de $BD ($PGHOST:$PGPORT)."
if "$PGBIN/pg_dump" -Fc -d "$BD" -f "$ARCHIVO" 2>>"$LOG" && "$PGBIN/pg_restore" --list "$ARCHIVO" >/dev/null 2>&1; then
  TAM=$(du -h "$ARCHIVO" | cut -f1)
  log INFO "Copia creada y verificada: $(basename "$ARCHIVO") ($TAM)."
else
  log ERROR "La copia fallo."; rm -f "$ARCHIVO"; exit 1
fi
ls -1t "$MANT/backups/${BD}_"*.dump 2>/dev/null | tail -n +8 | while read -r viejo; do
  rm -f "$viejo"; log INFO "Copia antigua eliminada: $(basename "$viejo")."
done
log INFO "Copias guardadas: $(ls -1 "$MANT/backups/${BD}_"*.dump | wc -l | tr -d ' ')."
