#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2025 DESY and the Constellation authors
# SPDX-License-Identifier: CC0-1.0

GROUP="altai"
SESSION="altai"
PLANES="plane_0"
# PLANES="plane_0 plane_1"                                              
DATA_DIR="data"
SAT_VENV="../.venv"

mkdir -p "$DATA_DIR"

hold() { echo "$1; echo '--- Finished. push enter to close ... '; read"; }

first=1
for plane in $PLANES; do
    cmd="$(hold "SatelliteAltai -n $plane -g $GROUP")"
    if (( first )); then
        tmux new-session -d -s "$SESSION" -n altai "$cmd"; first=0
    else
        tmux split-window -t "$SESSION:altai" "$cmd"
    fi
done

WCMD="flatpak run de.desy.constellation -t EudaqNativeWriter -n ALTAI -g $GROUP"
tmux new-window -t "$SESSION:" -n writer "$(hold "$WCMD")"

sleep 1

flatpak run --command=MissionControl de.desy.constellation -g "$GROUP" >/dev/null 2>&1 &

tmux select-window -t "$SESSION:altai"
exec tmux attach -t "$SESSION"
