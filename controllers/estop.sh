#!/usr/bin/env bash

set -euo pipefail

source "${HOME}/transbot_webapp/controllers/common.sh"

publish_zero_twist
stop_existing_controller
write_status "idle" "EMERGENCY_STOP" "null" "null" "null" "0.0" "0.0" "false"
echo "Emergency stop sent."
