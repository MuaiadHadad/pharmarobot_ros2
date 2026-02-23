# Copilot instructions — pharmarobot_ros2-master

Purpose: give an AI coding agent the minimal, repo-specific knowledge to make useful changes quickly.

**Quick snapshot**
- Monorepo of ROS2 packages (mixed C++ and Python) for a mobile robot: hardware driver, joystick input, teleop glue, and odometry filter.
- Important packages: `roboteq_ros2_driver` (motor controller driver), `joy_to_cmdvel` (C++ node translating joystick -> `cmd_vel`), `teleop_pharma` (launch orchestration), `kalman_odom` (odometry filtering).

**Build & run (developer shortcuts)**
- Preferred local build: run at workspace root: `colcon build` (note: repo ReadMe has a typo `colcum`). See [ReadMe.md](ReadMe.md).
- Docker helper scripts are provided for a reproducible environment: `build_and_run_docker.sh`, `run_docker_boot.sh`, `open_new_terminal_docker.sh` — use these when hardware access or matching ROS distro matters.
- Sample run commands:
  - `ros2 run joy_to_cmdvel joy_to_cmd_vel`
  - `ros2 launch roboteq_ros2_driver roboteq_ros2_driver.launch.py`

**Where to look for architecture & examples**
- Launch orchestration: `src/teleop_pharma/launch/teleop.launch.py` includes the roboteq launch and runs joystick nodes.
- Driver launch & config: `src/roboteq_ros2_driver/launch/roboteq_ros2_driver.launch.py` loads `config/roboteq/roboteq.yaml`.
- Driver implementation: `src/roboteq_ros2_driver/src/driver_dev.cpp` — declares parameters (e.g. `port`, `baud`, `open_loop`, `wheel_radius`, `wheelbase`, `encoder_cpr`) and shows how topics are created/published/subscribed.
- Joystick -> cmd_vel example: `src/joy_to_cmdvel/src/joy_to_cmd_vel.cpp` — publishing `cmd_vel` from `joy` topic with axis indices and scaling functions.

**Project-specific patterns & conventions**
- Mixed-language ROS2: C++ nodes live under `src/<pkg>/src/*.cpp`; Python packages use `setup.py` and `entry_points` (see `src/teleop_pharma/setup.py`).
- Runtime configuration prefers YAML files + launch parameters; prefer editing or adding YAML and wiring it through launch files rather than editing node source.
- Parameter discovery: nodes declare parameters using `declare_parameter` in C++ (see `driver_dev.cpp`); match those exact names in YAML/launch.
- Topic naming: `cmd_vel` and `odom` are central. To find pubs/subs, grep for `create_publisher`, `create_subscription`, or literal topic names.

**Common developer workflows an agent may need**
- To add or change a node parameter: update `config/*.yaml` and the package `launch/*.launch.py` that includes it.
- To debug hardware interactions: inspect `src/roboteq_ros2_driver/src/driver_dev.cpp` for serial usage and check `config/roboteq/roboteq.yaml` for `port`/`baud` values.
- Serial dependency: the repo relies on a non-deb `serial` library (see `src/roboteq_ros2_driver/README.md`) — build & install it if running locally.

**Useful repo search patterns (examples)**
- Find topic usage: `grep -R "cmd_vel" -n src/`
- Find node executables and where they’re launched: `grep -R "executable='" -n src/` or search for `Node(` in `launch` files.
- Find C++ parameter declarations: `grep -R "declare_parameter(" -n src/`

**CI / automation notes**
- There are GitHub Actions under `src/joystick_drivers/.github/workflows/` for different ROS distributions — copy or adapt these when adding CI for other packages.

If anything in these instructions is unclear or you'd like more detail (for example: precise launch-time examples, parameter lists from `driver_dev.cpp`, or suggested YAML snippets), tell me which section to expand and I'll update the file.
