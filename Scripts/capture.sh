#!/usr/bin/env bash
set -euo pipefail
: "${DEVICE_ID:?Choose an iPhone simulator}"
bundle=com.bibekmakaju.ptepractice
sim() { xcrun simctl "$@"; }
sim bootstatus "$DEVICE_ID" -b
sim ui "$DEVICE_ID" appearance dark
sim install "$DEVICE_ID" DerivedData/Build/Products/Debug-iphonesimulator/PTEPractice.app
data=$(sim get_app_container "$DEVICE_ID" "$bundle" data)
mkdir -p Screenshots
pages=(welcome home date skills training review saved empty-review profile plan day checkpoint mock timed library speaking writing reading listening)
for format in read repeatLine situation summary essay passage blank order audio dictation spoken; do
  pages+=("list-$format" "exercise-$format")
done
pages+=(correct feedback self-review results timeout)
n=0
for page in "${pages[@]}"; do
  n=$((n+1))
  file=$(printf "Screenshots/%02d-%s.png" "$n" "$page")
  echo "$file"
  marker="$data/Documents/ready-$page"
  rm -f "$marker"
  export SIMCTL_CHILD_PTE_PAGE="$page"
  sim launch --terminate-running-process "$DEVICE_ID" "$bundle"
  for attempt in {1..100}; do
    if [[ -e "$marker" ]]; then break; fi
    sleep 0.2
  done
  [[ -e "$marker" ]] || { echo "::error::No ready signal for $page"; exit 1; }
  for delay in 3 4 6; do
    sleep "$delay"
    sim io "$DEVICE_ID" screenshot --type=png "$file"
    if swift Scripts/check-frame.swift "$file"; then break; fi
    echo "Retrying blank frame for $page"
    rm -f "$file"
  done
  test -s "$file"
done
echo "Captured $n screens on $DEVICE_ID" >> "$GITHUB_STEP_SUMMARY"
