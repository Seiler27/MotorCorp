#!/bin/bash
# Mide cada segundo la CPU y la memoria de MotorCorp (Java) y de PostgreSQL,
# indicando en qué módulo se está trabajando. Uso: bash medir_modulos.sh [segundos_por_modulo]
OUT="$HOME/NetBeansProjects/MotorCorp/docs/monitoreo/rendimiento_cmd.csv"
SEG=${1:-40}
MODULOS=("Inicio de sesion" "Inicio" "Clientes" "Cola de espera" "Inventario" "Historial del taller" "Punto de venta" "Reportes")
if [ $# -gt 1 ]; then shift; MODULOS=("$@"); OUT="${OUT%.csv}_2.csv"; fi

PID=$(ps -Ao pid=,command= | grep "[m]otorcorp.MotorCorp" | grep -v "plexus-classworlds" | awk '{print $1}' | head -1)
if [ -z "$PID" ]; then
  echo "No encuentro MotorCorp abierto. Ejecutalo en NetBeans (Run) y vuelve a correr este script."
  exit 1
fi
echo "MotorCorp encontrado (proceso $PID). Cada modulo se mide $SEG segundos."
echo "fecha_hora,segundo,modulo,cpu_java_pct,ram_java_mb,cpu_postgres_pct,ram_postgres_mb" > "$OUT"
t=0
for M in "${MODULOS[@]}"; do
  printf "\a"
  echo ""
  echo ">>> AHORA: ve al modulo [$M] y usalo durante $SEG segundos"
  for ((i=1; i<=SEG; i++)); do
    J=$(ps -p "$PID" -o %cpu=,rss= 2>/dev/null)
    if [ -z "$J" ]; then echo ""; echo "MotorCorp se cerro. Resultados en: $OUT"; exit 0; fi
    JC=$(echo $J | awk '{print $1}')
    JR=$(echo $J | awk '{printf "%.1f", $2/1024}')
    P=$(ps -Ao %cpu=,rss=,comm= | awk '/postgres/ {c+=$1; r+=$2} END {printf "%.1f,%.1f", c, r/1024}')
    t=$((t+1))
    echo "$(date '+%Y-%m-%d %H:%M:%S'),$t,$M,$JC,$JR,$P" >> "$OUT"
    printf "\r   %-20s %2ds | CPU Java %5s%% | RAM Java %7s MB   " "$M" "$i" "$JC" "$JR"
    sleep 1
  done
done
echo ""
echo "Listo. Resultados en: $OUT"
