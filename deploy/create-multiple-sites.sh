#!/bin/bash

# Make sure the script has executable permissions (`chmod +x create-multiple-sites.sh`) before running.

set -e

# Path to the main Engage site creation script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CREATE_SITES_SCRIPT="$SCRIPT_DIR/create-sites.sh"

# Optional apps list (argument 1 if passed as --apps or list, or fall back to APPS_TO_INSTALL / ENGAGE_APPS) 
APPS_LIST="${APPS_TO_INSTALL:-${ENGAGE_APPS:-}}"

# Define the list of sites to create (or pass custom site names as arguments)
if [ "$#" -gt 0 ]; then
  SITE_LIST=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --apps)
        # Allow passing --apps <list> to create-multiple-sites.sh as well
        if [ -n "$2" ]; then
          APPS_LIST="$2"
          shift 2
        else
          echo "Error: --apps requires a non-empty list of apps."
          exit 1
        fi
        ;;
      --apps=*)
        APPS_LIST="${1#*=}"
        shift
        ;;
      *)
        SITE_LIST+=("$1")
        shift
        ;;
    esac
  done
else
  SITE_LIST=(
    "frontend.site"
    "nyeri.site"
    "taita.site"
    "muranga.site"
    "vihiga.site"
    "nandi.site"
    "homabay.site"
    "makueni.site"
  )
fi

echo "Starting multi-site creation for: ${SITE_LIST[*]}"

# Pass the entire list of sites as separate arguments to create-sites.engage.sh
# exec "$CREATE_SITES_SCRIPT" "${SITE_LIST[@]}"
if [ -n "$APPS_LIST" ]; then
  exec "$CREATE_SITES_SCRIPT" --apps "$APPS_LIST" "${SITE_LIST[@]}"
else
  exec "$CREATE_SITES_SCRIPT" "${SITE_LIST[@]}"
fi