#!/usr/bin/env bash

set -euo pipefail

source "${HOME}/transbot_webapp/controllers/common.sh"

stop_existing_controller
publish_zero_twist
write_status "idle" "STOPPED" "null" "null" "null" "0.0" "0.0" "false"
echo "Robot stopped."
