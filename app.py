from __future__ import annotations

import json
import subprocess
from pathlib import Path

from flask import Flask, jsonify, render_template


app = Flask(__name__)

APP_ROOT = Path(__file__).resolve().parent
STATUS_DIR = APP_ROOT / "status"
STATUS_FILE = STATUS_DIR / "robot_status.json"
CONTROLLERS_DIR = APP_ROOT / "controllers"

DEFAULT_STATUS = {
    "mode": "idle",
    "state": "UNKNOWN",
    "front": None,
    "left": None,
    "right": None,
    "speed": 0.0,
    "turn": 0.0,
    "running": False,
    "updated_at": None,
}


def load_status() -> dict:
    if not STATUS_FILE.exists():
        return DEFAULT_STATUS.copy()

    try:
        with STATUS_FILE.open("r", encoding="utf-8") as handle:
            payload = json.load(handle)
    except (OSError, json.JSONDecodeError):
        return DEFAULT_STATUS.copy()

    status = DEFAULT_STATUS.copy()
    status.update(payload)
    return status


def run_script(script_name: str) -> tuple[dict, int]:
    script_path = CONTROLLERS_DIR / script_name
    if not script_path.exists():
        return {"ok": False, "message": f"Missing script: {script_path}"}, 500

    try:
        completed = subprocess.run(
            [str(script_path)],
            capture_output=True,
            text=True,
            check=False,
            cwd=str(APP_ROOT),
        )
    except OSError as exc:
        return {"ok": False, "message": str(exc)}, 500

    payload = {
        "ok": completed.returncode == 0,
        "message": completed.stdout.strip() or completed.stderr.strip() or "No output",
    }
    return payload, 200 if completed.returncode == 0 else 500


@app.get("/")
def index():
    return render_template("index.html")


@app.get("/status")
def status():
    return jsonify(load_status())


@app.post("/start/adaptive")
def start_adaptive():
    payload, code = run_script("start_adaptive.sh")
    return jsonify(payload), code


@app.post("/start/state")
def start_state():
    payload, code = run_script("start_state.sh")
    return jsonify(payload), code


@app.post("/stop")
def stop_robot():
    payload, code = run_script("stop_robot.sh")
    return jsonify(payload), code


@app.post("/estop")
def estop():
    payload, code = run_script("estop.sh")
    return jsonify(payload), code


if __name__ == "__main__":
    STATUS_DIR.mkdir(parents=True, exist_ok=True)
    app.run(host="0.0.0.0", port=5000, debug=False)
