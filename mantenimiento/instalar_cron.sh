#!/bin/bash
# Instala las tareas de MotorCorp en el crontab del usuario sin borrar otras tareas que ya existan.
# Uso: bash instalar_cron.sh          -> instala el horario real
#      bash instalar_cron.sh prueba   -> agrega ademas un backup cada 2 minutos (solo para comprobar que cron funciona)
#      bash instalar_cron.sh quitar-prueba -> quita la linea de prueba
DIR="$(cd "$(dirname "$0")" && pwd)"
ACTUAL=$(crontab -l 2>/dev/null)
case "$1" in
  quitar-prueba) echo "$ACTUAL" | grep -v "PRUEBA-MOTORCORP" | crontab - ;;
  *) { echo "$ACTUAL" | grep -v "MotorCorp/mantenimiento\|MotorCorp: mantenimiento\|min hora dia mes" | sed '/^$/d'
       cat "$DIR/cron_motorcorp.txt"
       if [ "$1" = "prueba" ]; then
         echo "*/2 * * * * /bin/bash $DIR/backup.sh >> $DIR/logs/cron.log 2>&1 # PRUEBA-MOTORCORP"
       fi; } | crontab - ;;
esac
echo "Tareas programadas actualmente:"; crontab -l
