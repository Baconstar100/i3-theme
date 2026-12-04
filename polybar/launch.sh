#!/usr/bin/env bash
killall -q polybar
while pgrep -u $UID -x polybar >/dev/null; do sleep 0.2; done

MONITOR=DP-2 polybar --reload primary &
MONITOR=DP-0 polybar --reload secondary &
MONITOR=DP-4 polybar --reload secondary &
