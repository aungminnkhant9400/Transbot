#!/usr/bin/env bash

set -euo pipefail

source "${HOME}/transbot_webapp/controllers/common.sh"

source_ros_env
stop_existing_controller

if [[ ! -f "${ADAPTIVE_SCRIPT}" ]]; then
  echo "Missing controller: ${ADAPTIVE_SCRIPT}" >&2
  exit 1
fi

write_status "adaptive" "STARTING" "null" "null" "null" "0.0" "0.0" "true"
nohup python "${ADAPTIVE_SCRIPT}" >> "${STATUS_DIR}/adaptive_controller.log" 2>&1 &
echo $! > "${PID_FILE}"
echo "Adaptive avoidance started."
