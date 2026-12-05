#!/bin/bash
# Prueba de restauracion mensual: recupera la copia mas reciente en la base de PRUEBA motorcorp_prueba
# y compara la cantidad de registros con la base real. Nunca modifica motorcorp_db.
TAREA=RESTAURAR; source "$(dirname "$0")/comun.sh"; verificar
PRUEBA="motorcorp_prueba"
if [ "$PRUEBA" = "$BD" ]; then log ERROR "La base de prueba no puede ser la base real."; exit 1; fi
COPIA="${1:-$(ls -1t "$MANT/backups/${BD}_"*.dump 2>/dev/null | head -1)}"
if [ ! -f "$COPIA" ]; then log ERROR "No hay copias para restaurar. Ejecute primero backup.sh."; exit 1; fi
log INFO "Restaurando $(basename "$COPIA") en la base de prueba $PRUEBA."
"$PGBIN/dropdb" --if-exists "$PRUEBA" 2>>"$LOG" && "$PGBIN/createdb" "$PRUEBA" 2>>"$LOG" &&
"$PGBIN/pg_restore" -d "$PRUEBA" --no-owner "$COPIA" 2>>"$LOG" || { log ERROR "La restauracion fallo."; exit 1; }
OK=1
for t in clientes vehiculos productos ordenes_servicio comprobantes; do
  R=$("$PGBIN/psql" -d "$BD" -tAc "SELECT COUNT(*) FROM $t;" 2>/dev/null)
  P=$("$PGBIN/psql" -d "$PRUEBA" -tAc "SELECT COUNT(*) FROM $t;" 2>/dev/null)
  if [ "$R" = "$P" ]; then log INFO "Tabla $t: $P registros (coincide)."; else log WARN "Tabla $t: real=$R, copia=$P."; OK=0; fi
done
[ $OK = 1 ] && log INFO "Restauracion verificada: la copia es valida." || log WARN "La copia difiere de la base actual (puede haber cambios posteriores a la copia)."
