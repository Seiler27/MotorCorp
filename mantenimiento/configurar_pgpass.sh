#!/bin/bash
# Se ejecuta UNA sola vez. Guarda la contrasena de PostgreSQL en ~/.pgpass (archivo privado, permisos 600)
# para que los scripts y el cron funcionen sin escribir la contrasena en el codigo.
source "$(dirname "$0")/comun.sh"
PASS=$(grep '^db.password=' "$PROPS" | tail -1 | cut -d= -f2-)
touch ~/.pgpass; chmod 600 ~/.pgpass
grep -v "^$PGHOST:$PGPORT:\|^127.0.0.1:$PGPORT:" ~/.pgpass > ~/.pgpass.tmp 2>/dev/null; mv ~/.pgpass.tmp ~/.pgpass; chmod 600 ~/.pgpass
printf '%s:%s:*:%s:%s\n127.0.0.1:%s:*:%s:%s\n' "$PGHOST" "$PGPORT" "$PGUSER" "$PASS" "$PGPORT" "$PGUSER" "$PASS" >> ~/.pgpass
echo "Listo: ~/.pgpass configurado para $PGUSER en $PGHOST:$PGPORT (permisos 600)."
echo "Programas de PostgreSQL encontrados en: ${PGBIN:-NO ENCONTRADOS}"
