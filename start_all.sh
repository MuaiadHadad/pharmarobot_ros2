#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

ROS_DISTRO="${ROS_DISTRO:-humble}"
DO_BUILD="false"

if [[ "${1:-}" == "--build" ]]; then
  DO_BUILD="true"
fi

if [[ -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]]; then
  source "/opt/ros/${ROS_DISTRO}/setup.bash"
else
  echo "[ERROR] ROS ${ROS_DISTRO} não encontrado em /opt/ros/${ROS_DISTRO}."
  echo "        Define ROS_DISTRO corretamente ou corre dentro do container ROS."
  exit 1
fi

if [[ "$DO_BUILD" == "true" ]]; then
  echo "[INFO] A compilar workspace com colcon..."
  colcon build --symlink-install
fi

if [[ -f "install/setup.bash" ]]; then
  source "install/setup.bash"
else
  echo "[WARN] install/setup.bash não existe. Vou tentar build automático..."
  colcon build --symlink-install
  source "install/setup.bash"
fi

echo "[INFO] A lançar stack completa: teleop_pharma/teleop_launch.xml"
exec ros2 launch teleop_pharma teleop_launch.xml
