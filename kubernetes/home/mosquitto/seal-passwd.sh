#!/bin/sh
set -e
#
# Seals the broker's accounts into templates/mosquitto-passwd.yaml, hashed in the broker pod and never printed.
# Name every account each time. DRY_RUN=1 prints the accounts instead.
#
# Usage: sh kubernetes/home/mosquitto/seal-passwd.sh <account> [<account> ...]

cd "$(dirname "$0")/../../.."

[ $# -gt 0 ] || { echo "Usage: sh kubernetes/home/mosquitto/seal-passwd.sh <account> [<account> ...]" >&2; exit 1; }
for ACCOUNT in "$@"; do
    case "${ACCOUNT}" in
        ''|*[!a-z0-9-]*) echo "account must be lowercase letters, digits and dashes, got '${ACCOUNT}'" >&2; exit 1 ;;
    esac
done

[ -t 0 ] && trap 'stty echo' EXIT INT TERM
ACCOUNTS=""
for ACCOUNT in "$@"; do
    if [ -t 0 ]; then
        stty -echo
        printf 'Password of %s: ' "${ACCOUNT}" >&2; read -r PASSWORD; echo >&2
        printf 'Again: ' >&2; read -r AGAIN; echo >&2
        stty echo
        [ "${PASSWORD}" = "${AGAIN}" ] || { echo "the passwords of ${ACCOUNT} differ" >&2; exit 1; }
    else
        read -r PASSWORD
    fi
    [ -n "${PASSWORD}" ] || { echo "the password of ${ACCOUNT} is empty" >&2; exit 1; }
    ACCOUNTS="${ACCOUNTS}${ACCOUNT} ${PASSWORD}
"
done

# mosquitto_passwd is only in the broker's image
hash() {
    printf '%s' "${ACCOUNTS}" | kubectl -n mosquitto exec -i statefulset/mosquitto -- sh -c \
        'f=$(mktemp); trap "rm -f $f" EXIT
        while read -r u p; do mosquitto_passwd -b "$f" "$u" "$p" || exit 1; done; cat "$f"'
}

# Captured first, so a failure stops here
HASHES=$(hash)
if [ -n "${DRY_RUN}" ]; then
    printf '%s\n' "${HASHES}" | sed 's/^\([^:]*\):\(\$[0-9]*\$\).*/\1: \2 hash/'
else
    printf '%s\n' "${HASHES}" | sh scripts/seal-secret.sh -n mosquitto-passwd -N mosquitto -a home/mosquitto -k passwd
fi
