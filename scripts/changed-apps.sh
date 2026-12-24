#!/bin/sh
set -e
#
# Prints the apps changed since a git ref, one <group>/<app> per line, with every app of the library chart when that
# changed.
#
# Usage: sh scripts/changed-apps.sh <ref>

cd "$(dirname "$0")/.."

[ -n "$1" ] || { echo "Usage: sh scripts/changed-apps.sh <ref>" >&2; exit 1; }

# Captured first, so an unknown ref stops here
CHANGED=$(git diff --name-only "$1...HEAD")
{
    printf '%s\n' "${CHANGED}" | sed -n 's#^kubernetes/\([^_/][^/]*/[^/]*\)/.*#\1#p'
    if ! git diff --quiet "$1...HEAD" -- kubernetes/_library/app; then
        grep -l 'file://../../_library/app' kubernetes/*/*/Chart.yaml | cut -d/ -f2,3
    fi
} | sort -u | while read -r APP; do
    if [ -f "kubernetes/${APP}/Chart.yaml" ]; then echo "${APP}"; fi
done
