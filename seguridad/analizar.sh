#!/bin/bash
# Analisis estatico de seguridad de MotorCorp con SpotBugs + FindSecBugs.
# Uso: bash seguridad/analizar.sh   -> reporte en seguridad/reporte/
PROYECTO="$(cd "$(dirname "$0")/.." && pwd)"; cd "$PROYECTO"
if [ -z "$JAVA_HOME" ] && [ -x /usr/libexec/java_home ]; then export JAVA_HOME=$(/usr/libexec/java_home -v 26 2>/dev/null); fi
[ -n "$JAVA_HOME" ] && export PATH="$JAVA_HOME/bin:$PATH"
MVN=$(command -v mvn || ls "$HOME"/apache-maven-*/bin/mvn 2>/dev/null | head -1)
[ -z "$MVN" ] && { echo "No se encontro Maven."; exit 1; }
ultima() { curl -s --max-time 15 "https://repo.maven.apache.org/maven2/$1/maven-metadata.xml" | sed -n 's:.*<release>\(.*\)</release>.*:\1:p'; }
SB=$(ultima com/github/spotbugs/spotbugs-maven-plugin); FSB=$(ultima com/h3xstream/findsecbugs/findsecbugs-plugin)
ARGS=""; [ -n "$SB" ] && ARGS="$ARGS -Dspotbugs.plugin.version=$SB"; [ -n "$FSB" ] && ARGS="$ARGS -Dfindsecbugs.version=$FSB"
echo ">> SpotBugs plugin: ${SB:-version del pom} | FindSecBugs: ${FSB:-version del pom}"
# Se compila con nivel 21 solo para el analisis (SpotBugs aun no lee todas las clases de Java 26)
echo ">> Compilando y analizando el codigo..."
"$MVN" -q $ARGS -Dmaven.compiler.release=21 -DskipTests clean compile spotbugs:spotbugs || { echo "ERROR en el analisis."; exit 1; }
DEST="$PROYECTO/seguridad/reporte"; mkdir -p "$DEST"
cp target/reports/spotbugs.html "$DEST/spotbugs.html" || { echo "No se genero el reporte."; exit 1; }
python3 - "$DEST/spotbugs.html" <<'PY'
import re, html, sys
t = html.unescape(re.sub(r'<[^>]+>', '\n', re.sub(r'<script.*?</script>|<style.*?</style>', '', open(sys.argv[1], encoding='utf-8').read(), flags=re.S)))
t = re.sub(r'\n\s*\n+', '\n', t)
m = re.search(r'(\d+) lines of code analyzed,\s*in (\d+) classes', t)
if m: print(f">> Codigo analizado: {m[1]} lineas en {m[2]} clases")
for k in ['High Priority Warnings', 'Medium Priority Warnings', 'Low Priority Warnings', 'Total Warnings']:
    v = re.search(re.escape(k) + r'\n(\d+)', t); print(f"   {k}: {v[1] if v else 0}")
s = t[t.index('Summary'):t.index('Warnings\nClick')]
print(">> Por categoria:"); [print(f"   {a}: {b}") for a, b in re.findall(r'\n([A-Za-z ]+ Warnings)\n(\d+)', s)]
PY
echo ">> Reporte guardado en: $DEST/spotbugs.html (abrir con: open \"$DEST/spotbugs.html\")"
