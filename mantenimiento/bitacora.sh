#!/bin/bash
# Archivo semanal de la bitacora logs/motorcorp.log: la comprime con fecha y la deja vacia (conserva 8 semanas).
TAREA=BITACORA; source "$(dirname "$0")/comun.sh"
BIT="$PROYECTO/logs/motorcorp.log"; DEST="$PROYECTO/logs/archivo"; mkdir -p "$DEST"
if [ ! -s "$BIT" ]; then log WARN "La bitacora no existe o esta vacia; no hay nada que archivar."; exit 0; fi
LINEAS=$(wc -l < "$BIT" | tr -d ' ')
ARCH="$DEST/motorcorp_$(date '+%Y-%m-%d_%H%M').log.gz"
if gzip -c "$BIT" > "$ARCH"; then
  : > "$BIT"; log INFO "Bitacora archivada: $(basename "$ARCH") ($LINEAS lineas). motorcorp.log quedo vacia."
else
  log ERROR "No se pudo archivar la bitacora."; exit 1
fi
ls -1t "$DEST"/motorcorp_*.log.gz 2>/dev/null | tail -n +9 | while read -r v; do rm -f "$v"; log INFO "Archivo antiguo eliminado: $(basename "$v")."; done
