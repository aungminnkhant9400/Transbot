# Transbot Control Panel

Small Flask dashboard for a Yahboom Transbot running ROS Melodic on Ubuntu 18.04.

## Files

- `app.py` runs the Flask server.
- `templates/index.html` renders the mobile dashboard.
- `static/style.css` contains the dark theme UI.
- `controllers/*.sh` starts and stops the ROS controllers.
- `status/robot_status.json` stores the latest robot status for `/status`.

## Run Flask

1. Install Flask if needed:

   ```bash
   python3 -m pip install flask
   ```

2. Make the shell scripts executable:

   ```bash
   chmod +x ~/transbot_webapp/controllers/*.sh
   ```

3. Start the dashboard:

   ```bash
   cd ~/transbot_webapp
   python3 app.py
   ```

4. Open the app from your phone on the same network:

   ```text
   http://<robot-ip>:5000
   ```

## Test Endpoints

Check the live status:

```bash
curl http://localhost:5000/status
```

Start adaptive avoidance:

```bash
curl -X POST http://localhost:5000/start/adaptive
```

Start state avoidance:

```bash
curl -X POST http://localhost:5000/start/state
```

Stop the robot:

```bash
curl -X POST http://localhost:5000/stop
```

Emergency stop:

```bash
curl -X POST http://localhost:5000/estop
```

## Notes

- The shell scripts expect your controller files here:
  - `~/day2_avoidance/state_avoidance.py`
  - `~/day2_avoidance/adaptive_state_avoidance.py`
- The scripts source `/opt/ros/melodic/setup.bash` and `~/catkin_ws/devel/setup.bash` if they exist.
- The web app reads `~/transbot_webapp/status/robot_status.json`. If it does not exist, `/status` returns a safe idle default.
