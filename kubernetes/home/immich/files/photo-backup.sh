#!/bin/sh
set -eu

CRYPT_PASSWORD_OBSCURED=$(printf %s "${CRYPT_PASSWORD}" | rclone obscure -)
CRYPT_SALT_OBSCURED=$(printf %s "${CRYPT_SALT}" | rclone obscure -)
export RCLONE_CONFIG_CRYPT_PASSWORD="${CRYPT_PASSWORD_OBSCURED}"
export RCLONE_CONFIG_CRYPT_PASSWORD2="${CRYPT_SALT_OBSCURED}"

# By size only: the time of an object can't be changed once it is archived
for DIR in library upload; do
    rclone copy "/data/${DIR}" "crypt:immich/${DIR}" \
        --fast-list --size-only --transfers 4 --stats-one-line --stats 5m -v
done
