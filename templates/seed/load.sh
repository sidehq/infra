#!/bin/sh
set -eu

for seed in $SEEDS; do
  file=${seed%%:*}
  table=${seed#*:}
  has_rows=$(psql "$DATABASE_URL" -tAc "SELECT EXISTS (SELECT 1 FROM $table)")
  if [ "$has_rows" = "t" ]; then
    echo "salta $file: $table ya tiene filas"
    continue
  fi
  # Un .gz cortado pasaría por el pipe sin error y se guardaría a medias
  gunzip -t "/tmp/$file"
  echo "carga $file"
  gunzip -c "/tmp/$file" | psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -q --single-transaction -o /dev/null
done
