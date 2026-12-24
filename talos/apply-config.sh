#!/bin/sh
set -e

cd "$(dirname "$0")"

while getopts b:c:n: flag;
do
    case ${flag} in
        b) BOARD=${OPTARG} ;;
        c) CLUSTER_NAME=${OPTARG} ;;
        n) NODE_NAME=${OPTARG} ;;
        *) exit 1 ;;
    esac
done

if [ -z "${BOARD}" ] || [ -z "${CLUSTER_NAME}" ] || [ -z "${NODE_NAME}" ]; then
    echo "Usage: sh apply-config.sh -b <board> -c <cluster-name> -n <node-name>" >&2
    exit 1
fi

sh gen-config.sh -b "${BOARD}" -c "${CLUSTER_NAME}" -n "${NODE_NAME}"

echo "Applying config for '${NODE_NAME}'"
if OUTPUT=$(talosctl apply-config \
    --nodes "${NODE_NAME}" \
    --file "gen/${NODE_NAME}.yaml" \
    --mode auto 2>&1); then
    echo "${OUTPUT}"
    echo "Applied config for '${NODE_NAME}'"
    exit 0
fi
echo "${OUTPUT}"

if echo "${OUTPUT}" | grep -qE "tls: certificate required|certificate signed by unknown authority"; then
    echo "'${NODE_NAME}' is still in maintenance mode, retrying with --insecure"
    if talosctl apply-config \
        --nodes "${NODE_NAME}" \
        --file "gen/${NODE_NAME}.yaml" \
        --mode auto \
        --insecure; then
        echo "Applied config for '${NODE_NAME}'"
        exit 0
    fi
fi

echo "Failed to apply config for '${NODE_NAME}'"
exit 1
