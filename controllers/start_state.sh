#!/usr/bin/env bash

set -euo pipefail

source "${HOME}/transbot_webapp/controllers/common.sh"

source_ros_env
stop_existing_controller

if [[ ! -f "${STATE_SCRIPT}" ]]; then
  echo "Missing controller: ${STATE_SCRIPT}" >&2
  exit 1
fi

write_status "state" "STARTING" "null" "null" "null" "0.0" "0.0" "true"
nohup python "${STATE_SCRIPT}" >> "${STATUS_DIR}/state_controller.log" 2>&1 &
echo $! > "${PID_FILE}"
echo "State avoidance started."
