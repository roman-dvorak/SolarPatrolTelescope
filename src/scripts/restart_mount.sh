#!/bin/bash
# Restart uzlu mount bez vypnuti PC.
#   restart_mount.sh              restart BEZ kalibrace montaze (poloha z config/mount.json)
#   restart_mount.sh --calibrate  restart vcetne uvodni kalibrace (montaz se pohne!)
#   restart_mount.sh --reinit-motors  bez kalibrace, ale s plnou inicializaci radicu motoru;
#                                 poloha os pak neplati (nastavit stred nebo zkalibrovat)
#
# Uzel po ukonceni znovu spusti roslaunch (respawn v patrola.launch). Pokud to do 15 s
# neudela (roslaunch bezi jeste se starym launch souborem), spusti se uzel samostatne.
#
# Po restartu je hodinovy stroj i automaticka kopule vypnuta, je treba je znovu zapnout.

export LD_LIBRARY_PATH=/home/odroid/arom_ws/devel/lib:/opt/ros/kinetic/lib
export ROS_LOG_DIR=/storage/log/ros
export PYTHONUNBUFFERED=1
source /opt/ros/kinetic/setup.bash
source /home/odroid/arom_ws/devel/setup.bash

LOG=/storage/log/mount.log
ARGS="--no-calibration"
[ "$1" == "--reinit-motors" ] && ARGS="--reinit-motors"
if [ "$1" == "--calibrate" ]; then
    ARGS=""
    rosparam delete /mount/calibrated 2> /dev/null
fi

PIDS=$(pgrep -f 'SolarPatrolTelescope/src/mount( |$)')
if [ -n "$PIDS" ]; then
    echo "Ukoncuji mount (pid $PIDS)"
    kill -INT $PIDS
    # Novy kod skonci hned. Stara verze po zastaveni motoru 5 s ceka a pak vypina PC,
    # proto se po 3 s pripadny zbyly proces zabije natvrdo.
    for i in 1 2 3 4 5 6; do
        sleep 0.5
        pgrep -f 'SolarPatrolTelescope/src/mount( |$)' > /dev/null || break
    done
    PIDS=$(pgrep -f 'SolarPatrolTelescope/src/mount( |$)')
    if [ -n "$PIDS" ]; then
        echo "Proces stale bezi, kill -9"
        kill -9 $PIDS
        sleep 1
    fi
fi

for i in $(seq 15); do
    sleep 1
    if pgrep -f 'SolarPatrolTelescope/src/mount( |$)' > /dev/null; then
        echo "Uzel mount znovu spustil roslaunch"
        exit 0
    fi
done

echo "Startuji mount $ARGS (log: $LOG)"
echo "==== restart $(date) $ARGS" >> $LOG
setsid nohup rosrun solar_patrol_telescope mount __name:=mount $ARGS >> $LOG 2>&1 < /dev/null &
sleep 1
