#!/bin/bash
# Genera el paquete de instalacion de MotorCorp en dist/MotorCorp-1.0/ (y su .zip).
# Uso: bash despliegue/empaquetar.sh
PROYECTO="$(cd "$(dirname "$0")/.." && pwd)"; cd "$PROYECTO"
# Java 26 y Maven (la Terminal no siempre conoce las rutas de NetBeans)
if [ -z "$JAVA_HOME" ] && [ -x /usr/libexec/java_home ]; then export JAVA_HOME=$(/usr/libexec/java_home -v 26 2>/dev/null); fi
[ -n "$JAVA_HOME" ] && export PATH="$JAVA_HOME/bin:$PATH"
MVN=$(command -v mvn || ls "$HOME"/apache-maven-*/bin/mvn 2>/dev/null | head -1)
if [ -z "$MVN" ]; then echo "No se encontro Maven."; exit 1; fi
echo ">> Java: $(java -version 2>&1 | head -1)"
echo ">> Compilando, probando y empaquetando con Maven..."
"$MVN" -q clean package || { echo "ERROR: la compilacion o las pruebas fallaron."; exit 1; }
DIST="$PROYECTO/dist/MotorCorp-1.0"; rm -rf "$PROYECTO/dist"; mkdir -p "$DIST"
cp target/MotorCorp-1.0.jar "$DIST/"
cp src/main/resources/db.properties.example "$DIST/db.properties.ejemplo"
cat > "$DIST/iniciar.command" <<'EOS'
#!/bin/bash
cd "$(dirname "$0")" && java -jar MotorCorp-1.0.jar
EOS
printf '@echo off\r\ncd /d "%%~dp0"\r\njava -jar MotorCorp-1.0.jar\r\n' > "$DIST/iniciar.bat"
chmod +x "$DIST/iniciar.command"
cat > "$DIST/LEEME.txt" <<'EOS'
MotorCorp 1.0 - Instalacion en una estacion del taller
1. Instalar Java (JRE/JDK 26).
2. Copiar esta carpeta a la computadora.
3. Copiar db.properties.ejemplo como db.properties y completar:
   db.url=jdbc:postgresql://IP_DEL_SERVIDOR:5433/motorcorp_db
   db.usuario y db.password (los entrega el administrador).
4. Abrir con doble clic: iniciar.command (Mac) o iniciar.bat (Windows),
   o desde la consola: java -jar MotorCorp-1.0.jar
La bitacora se guarda en la carpeta logs/ junto al programa.
EOS
(cd "$PROYECTO/dist" && zip -qr MotorCorp-1.0.zip MotorCorp-1.0)
echo ">> Listo:"; ls -lh "$DIST" "$PROYECTO/dist/MotorCorp-1.0.zip"
