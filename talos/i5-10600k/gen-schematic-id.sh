#!/bin/bash
set -euo pipefail

NODE_NAME=$1

curl --silent --show-error --fail https://factory.talos.dev/schematics \
    --header 'Content-Type: application/json' \
    --data '
    customization:
        extraKernelArgs:
            - talos.hostname='"${NODE_NAME}"'
        systemExtensions:
            officialExtensions:
                - siderolabs/i915
                - siderolabs/intel-ucode
                - siderolabs/realtek-firmware
                - siderolabs/zfs
    ' | jq --raw-output '.id // error("no schematic ID from factory.talos.dev")'
