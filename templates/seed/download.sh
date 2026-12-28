#!/bin/sh
set -eu

for seed in $SEEDS; do
  file=${seed%%:*}
  echo "descarga $file"
  curl -fsS --retry 3 --aws-sigv4 "aws:amz:auto:s3" \
    --user "$R2_ACCESS_KEY_ID:$R2_SECRET_ACCESS_KEY" \
    "https://$R2_ACCOUNT_ID.r2.cloudflarestorage.com/$R2_BUCKET/$file" -o "/tmp/$file"
done
