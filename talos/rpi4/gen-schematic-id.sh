#!/bin/bash
set -euo pipefail

NODE_NAME=$1

curl --silent --show-error --fail https://factory.talos.dev/schematics \
    --header 'Content-Type: application/json' \
    --data '
    overlay:
        image: siderolabs/sbc-raspberrypi
        name: rpi_generic
    customization:
        extraKernelArgs:
            - talos.hostname='"${NODE_NAME}"'
        systemExtensions:
            officialExtensions:
    ' | jq --raw-output '.id // error("no schematic ID from factory.talos.dev")'
