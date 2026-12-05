#!/bin/bash
# Funciones comunes de los scripts de mantenimiento de MotorCorp.
# Lee los datos de conexion desde db.properties; la contrasena se toma de ~/.pgpass.
MANT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROYECTO="$(dirname "$MANT")"
PROPS="$PROYECTO/src/main/resources/db.properties"
LOG="$MANT/logs/mantenimiento.log"
mkdir -p "$MANT/logs" "$MANT/backups"

URL=$(grep '^db.url=' "$PROPS" | tail -1 | cut -d= -f2-)
PGHOST=$(echo "$URL" | sed -E 's#jdbc:postgresql://([^:/]+).*#\1#')
PGPORT=$(echo "$URL" | sed -E 's#jdbc:postgresql://[^:/]+:([0-9]+)/.*#\1#')
BD=$(echo "$URL" | sed -E 's#.*/([^/?]+).*#\1#')
PGUSER=$(grep '^db.usuario=' "$PROPS" | tail -1 | cut -d= -f2-)
export PGHOST PGPORT PGUSER

# Busca los programas de PostgreSQL (cron no conoce el PATH del usuario)
for d in /Library/PostgreSQL/18/bin /opt/homebrew/opt/postgresql@18/bin /usr/local/opt/postgresql@18/bin \
         /Applications/Postgres.app/Contents/Versions/18/bin /Applications/Postgres.app/Contents/Versions/latest/bin; do
  if [ -x "$d/pg_dump" ]; then PGBIN="$d"; break; fi
done
[ -z "$PGBIN" ] && PGBIN="$(dirname "$(command -v pg_dump 2>/dev/null)")"

# Registro con fecha, nivel y tarea: 2026-11-30 03:00:01 INFO  [BACKUP] mensaje
log() { printf '%s %-5s [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" "$TAREA" "$2" | tee -a "$LOG"; }

verificar() {
  if [ ! -x "$PGBIN/pg_dump" ]; then log ERROR "No se encontro pg_dump de PostgreSQL 18."; exit 1; fi
  if ! "$PGBIN/pg_isready" -q; then log ERROR "PostgreSQL no responde en $PGHOST:$PGPORT."; exit 1; fi
}
