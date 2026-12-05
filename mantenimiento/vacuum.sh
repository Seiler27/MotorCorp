#!/bin/bash
# Limpieza semanal de la base de datos: VACUUM ANALYZE (elimina filas muertas y actualiza estadisticas).
TAREA=VACUUM; source "$(dirname "$0")/comun.sh"; verificar
muertas() { "$PGBIN/psql" -d "$BD" -tAc "SELECT COALESCE(SUM(n_dead_tup),0) FROM pg_stat_user_tables;"; }
ANTES=$(muertas)
log INFO "Inicio de VACUUM ANALYZE en $BD. Filas muertas antes: $ANTES."
if "$PGBIN/psql" -d "$BD" -qc "VACUUM ANALYZE;" 2>>"$LOG"; then
  sleep 2; log INFO "VACUUM ANALYZE terminado. Filas muertas despues: $(muertas)."
else
  log ERROR "VACUUM ANALYZE fallo."; exit 1
fi
