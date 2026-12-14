#!/usr/bin/env sh
#
# Builds the docs site into site/.
#
# Usage: scripts/docs.sh

set -eu

cd "$(dirname "$0")/.."

{
    printf '# Apps\n\nThe apps with `deploy: true` in their `argocd.yaml`, as `kubernetes/<group>/<app>`.\n'
    group=
    for file in kubernetes/*/*/argocd.yaml; do
        [ "$(yq '.deploy' "${file}")" = true ] || continue
        dir=${file%/argocd.yaml}
        next=${dir#kubernetes/}
        next=${next%/*}
        if [ "${next}" != "${group}" ]; then
            group=${next}
            printf '\n## %s\n\n| App | Description |\n|---|---|\n' "${group}"
        fi
        printf '| [%s](https://github.com/davydehaas98/homelab/tree/main/%s) | %s |\n' \
            "${dir##*/}" "${dir}" "$(yq '.description // ""' "${file}")"
    done
} >docs/apps.md

zensical build --clean --strict
