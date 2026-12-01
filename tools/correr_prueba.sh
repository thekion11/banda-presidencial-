#!/usr/bin/env bash
# Corre una prueba de Godot y la corta en cuanto aparece un error de script (SCRIPT ERROR, Parse Error, Could not find type) o se pasa del límite.
# Antes una prueba que no compilaba seguía colgada hasta el tiempo máximo (8 minutos por prueba en el CI; hallazgo B1 de docs/PLAN_TERMINAR_EL_JUEGO.md).
# Uso: tools/correr_prueba.sh <límite_en_segundos> <archivo_de_registro> <comando de godot...>
# Salida: el código de la prueba; 3 si hubo error de script; 124 si se pasó del límite. Imprime el registro al terminar.
limite="$1"; log="$2"; shift 2
"$@" > "$log" 2>&1 &
pid=$!
inicio=$SECONDS
patron="SCRIPT ERROR|Parse Error|Could not find type"
while kill -0 "$pid" 2>/dev/null; do
  if grep -qE "$patron" "$log"; then
    kill "$pid" 2>/dev/null; sleep 1; kill -9 "$pid" 2>/dev/null
    cat "$log"; echo "ERROR DE SCRIPT: la prueba se cortó al aparecer"; exit 3
  fi
  if [ $((SECONDS - inicio)) -ge "$limite" ]; then
    kill "$pid" 2>/dev/null; sleep 1; kill -9 "$pid" 2>/dev/null
    cat "$log"; echo "TIEMPO AGOTADO: más de ${limite} s"; exit 124
  fi
  sleep 1
done
wait "$pid"; rc=$?
cat "$log"
grep -qE "$patron" "$log" && exit 3
exit "$rc"
