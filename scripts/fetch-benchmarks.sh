#!/usr/bin/env bash
# Fetch the TravelPlanner and TripTailor benchmark repositories used by
# `python -m orchestrator.export_eval`.
#
# They are not vendored in this repository: together they are ~300 MB of data
# that most users never touch. Run this script only if you want to reproduce
# the benchmark export.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="${ROOT}/third_party"
mkdir -p "${DEST}"

clone_if_missing() {
  local name="$1" url="$2"
  if [ -d "${DEST}/${name}/.git" ]; then
    echo "[skip] ${name} already present"
  else
    echo "[clone] ${name}"
    git clone --depth 1 "${url}" "${DEST}/${name}"
  fi
}

clone_if_missing TravelPlanner https://github.com/OSU-NLP-Group/TravelPlanner.git
clone_if_missing TripTailor   https://github.com/swxkfm/TripTailor.git

echo
echo "Done. Benchmarks live in ${DEST}"
echo "TravelPlanner needs its database download — see third_party/TravelPlanner/README.md"
