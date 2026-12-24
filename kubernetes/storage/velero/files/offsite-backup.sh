#!/bin/sh
set -eu

CRYPT_PASSWORD_OBSCURED=$(printf %s "${CRYPT_PASSWORD}" | rclone obscure -)
CRYPT_SALT_OBSCURED=$(printf %s "${CRYPT_SALT}" | rclone obscure -)
export RCLONE_CONFIG_CRYPT_PASSWORD="${CRYPT_PASSWORD_OBSCURED}"
export RCLONE_CONFIG_CRYPT_PASSWORD2="${CRYPT_SALT_OBSCURED}"

for BUCKET in ${BUCKETS}; do
    # An empty source would empty the copy too
    if [ -z "$(rclone lsf "seaweedfs:${BUCKET}" | head -n 1)" ]; then
        echo "The bucket ${BUCKET} is empty or can't be read" >&2
        exit 1
    fi
    rclone sync "seaweedfs:${BUCKET}" "crypt:${BUCKET}" \
        --fast-list --update --use-server-modtime --transfers 8 --stats-one-line --stats 5m -v
done
