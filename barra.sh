#!/bin/bash

# Bucle infinito
while true; do
    # 1. Obtener la batería (si no existe, muestra N/A)
    BAT=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo "N/A")
    
    # 2. Obtener el volumen actual y estado de mute con pactl (PulseAudio / PipeWire)
    VOLUMEN="N/A"
    if command -v pactl &> /dev/null; then
        VOL_INFO=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null)
        MUTE_INFO=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null)
        
        if echo "$MUTE_INFO" | grep -q "yes"; then
            VOLUMEN="Mute"
        else
            # Extraer el porcentaje del volumen (ej: "  Volume: front-left: 65536 / 100% / ..." -> extrae 100%)
            VOLUMEN=$(echo "$VOL_INFO" | grep -oP '\d+(?=%)' | head -n 1)
            if [ -n "$VOLUMEN" ]; then
                VOLUMEN="${VOLUMEN}%"
            else
                VOLUMEN="N/A"
            fi
        fi
    fi

    # 3. Obtener la hora actual
    HORA=$(TZ="America/Monterrey" date "+%H:%M:%S")

    BOTON_ARCHIVOS="%{A:thunar:} Archivos %{A}"
    BOTON_WEB="%{A:firefox:} Navegador %{A}"
    BOTON_TERMINAL="%{A:alacritty:} Terminal %{A}"
    BOTON_NOTAS="%{A:obsidian:} Notas %{A}"
    
    # 4. Formatear la salida para lemonbar
    # %{L} alinea a la izquierda, %{r} alinea a la derecha
    echo "%{L}${BOTON_ARCHIVOS} | ${BOTON_WEB} | ${BOTON_TERMINAL} | ${BOTON_NOTAS}  %{r}  Vol: $VOLUMEN | Batería: $BAT% | $HORA "
    
    # Esperar 1 segundo antes de la siguiente actualización
    sleep 1
done
