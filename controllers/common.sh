#!/usr/bin/env bash

set -euo pipefail

APP_ROOT="${HOME}/transbot_webapp"
STATUS_DIR="${APP_ROOT}/status"
STATUS_FILE="${STATUS_DIR}/robot_status.json"
PID_FILE="${STATUS_DIR}/controller.pid"
STATE_SCRIPT="${HOME}/day2_avoidance/state_avoidance.py"
ADAPTIVE_SCRIPT="${HOME}/day2_avoidance/adaptive_state_avoidance.py"

ensure_dirs() {
  mkdir -p "${STATUS_DIR}"
}

source_ros_env() {
  if [[ -f "/opt/ros/melodic/setup.bash" ]]; then
    # shellcheck source=/dev/null
    source "/opt/ros/melodic/setup.bash"
  fi

  if [[ -f "${HOME}/catkin_ws/devel/setup.bash" ]]; then
    # shellcheck source=/dev/null
    source "${HOME}/catkin_ws/devel/setup.bash"
  fi
}

write_status() {
  local mode="$1"
  local state="$2"
  local front="$3"
  local left="$4"
  local right="$5"
  local speed="$6"
  local turn="$7"
  local running="$8"
  local updated_at
  local temp_file

  ensure_dirs
  updated_at="$(date --iso-8601=seconds)"
  temp_file="${STATUS_FILE}.tmp"

  cat > "${temp_file}" <<EOF
{
  "mode": "${mode}",
  "state": "${state}",
  "front": ${front},
  "left": ${left},
  "right": ${right},
  "speed": ${speed},
  "turn": ${turn},
  "running": ${running},
  "updated_at": "${updated_at}"
}
EOF

  mv "${temp_file}" "${STATUS_FILE}"
}

stop_existing_controller() {
  ensure_dirs

  if [[ -f "${PID_FILE}" ]]; then
    local pid
    pid="$(cat "${PID_FILE}")"

    if [[ -n "${pid}" ]] && kill -0 "${pid}" 2>/dev/null; then
      kill "${pid}" 2>/dev/null || true
      sleep 1
      kill -9 "${pid}" 2>/dev/null || true
    fi
  fi

  pkill -f "${STATE_SCRIPT}" 2>/dev/null || true
  pkill -f "${ADAPTIVE_SCRIPT}" 2>/dev/null || true
  rm -f "${PID_FILE}"
}

publish_zero_twist() {
  source_ros_env
  rostopic pub -1 /cmd_vel geometry_msgs/Twist \
    "{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}" \
    >/dev/null 2>&1 || true
}
