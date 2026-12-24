#!/bin/sh
set -eu

ZONE=/sys/class/thermal/thermal_zone0
[ "$(cat "${ZONE}/type")" = "package-thermal" ] || { echo "thermal_zone0 is not package-thermal"; exit 1; }

# Highest first, so the trip points stay in order while they are raised
COUNT=0
TRIPS=""
for DEGREES in ${TRIP_POINTS}; do
    COUNT=$((COUNT + 1))
    TRIPS="${COUNT}:${DEGREES} ${TRIPS}"
done
for TRIP in ${TRIPS}; do
    N=${TRIP%:*}
    [ "$(cat "${ZONE}/trip_point_${N}_type")" = "active" ] || { echo "trip point ${N} is not active"; exit 1; }
    echo "${TRIP#*:}000" > "${ZONE}/trip_point_${N}_temp"
done
for N in 1 2 3 4 5; do echo "trip point ${N}: $(cat "${ZONE}/trip_point_${N}_temp")"; done

trap 'exit 0' TERM
while true; do sleep 3600 & wait $!; done
