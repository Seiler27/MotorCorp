# Mantenimiento de MotorCorp

| Script | Qué hace | Frecuencia (cron) |
|---|---|---|
| `backup.sh` | Copia de `motorcorp_db` con `pg_dump` (formato custom), la verifica y conserva las 7 más recientes en `backups/`. | Diaria, 21:00 |
| `vacuum.sh` | `VACUUM ANALYZE` y registra las filas muertas antes y después. | Semanal, sábado 21:30 |
| `bitacora.sh` | Comprime `logs/motorcorp.log` en `logs/archivo/` y la deja vacía (conserva 8 semanas). | Semanal, sábado 21:45 |
| `restaurar.sh` | Restaura la última copia en la base de prueba `motorcorp_prueba` y compara los registros con la base real. | Mensual, día 1 a las 22:00 |

Configuración inicial (una sola vez): `bash configurar_pgpass.sh`.
Cada ejecución queda registrada en `logs/mantenimiento.log` con fecha, nivel (INFO, WARN, ERROR) y tarea.
Las copias y los logs no se suben a GitHub (`.gitignore`) porque contienen datos de clientes.
