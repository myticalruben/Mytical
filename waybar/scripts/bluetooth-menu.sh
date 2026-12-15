#!/usr/bin/env bash
# Clic derecho en el modulo bluetooth de waybar: pregunta con rofi si apagar
# (o encender, si ya esta apagado) el controlador y ejecuta la opcion elegida.
set -u

if ! command -v bluetoothctl >/dev/null 2>&1; then
    notify-send "Bluetooth" "bluetoothctl no esta instalado" 2>/dev/null || true
    exit 1
fi

if ! bluetoothctl show 2>/dev/null | grep -q "Controller"; then
    notify-send "Bluetooth" "No hay ningun controlador Bluetooth" 2>/dev/null || true
    exit 1
fi

if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    question="¿Apagar el Bluetooth?"
    yes_label="Sí, apagar"
    action="off"
else
    question="¿Encender el Bluetooth?"
    yes_label="Sí, encender"
    action="on"
fi

choice=$(printf '%s\nNo\n' "$yes_label" \
    | rofi -dmenu -i -p "Bluetooth" -mesg "$question") || exit 0

[ "$choice" = "$yes_label" ] || exit 0

if bluetoothctl power "$action" >/dev/null 2>&1; then
    state=$([ "$action" = "on" ] && echo encendido || echo apagado)
    notify-send "Bluetooth" "Bluetooth $state" 2>/dev/null || true
else
    notify-send "Bluetooth" "No se pudo cambiar el estado del Bluetooth" 2>/dev/null || true
    exit 1
fi
