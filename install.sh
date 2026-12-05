#!/usr/bin/env bash
set -e

# ==============================================================================
# SCRIPT TRYHARD DE INSTALACIÓN Y DESPLIEGUE PARA NANOX (X11 WM + RAYLIB RUNNER)
# ==============================================================================

VERDE="\033[1;32m"
AZUL="\033[1;34m"
ROJO="\033[1;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"

echo -e "${AZUL}[*] Actualizando sistema e instalando dependencias base (git, compilador, X11)...${RESET}"

if command -v xbps-install &> /dev/null; then
    sudo xbps-install -Syu
    sudo xbps-install -y libX11-devel git base-devel
elif command -v pacman &> /dev/null; then
    sudo pacman -Syu --noconfirm
    sudo pacman -S --needed --noconfirm libx11 base-devel git
elif command -v apt &> /dev/null; then
    sudo apt update
    sudo apt install -y libx11-dev build-essential git
fi

# Instalar lemonbar-xft si no está instalado
if ! command -v lemonbar &> /dev/null; then
    echo -e "${AZUL}[*] Instalando lemonbar-xft desde repositorio...${RESET}"
    TMP_DIR=$(mktemp -d)
    git clone https://github.com/KryptosLogic/lemonbar-xft.git "$TMP_DIR/lemonbar-xft"
    cd "$TMP_DIR/lemonbar-xft"
    make
    sudo make install
    cd - > /dev/null
    rm -rf "$TMP_DIR"
else
    echo -e "${VERDE}[+] lemonbar ya está instalado.${RESET}"
fi

# ==============================================================================
# INSTALACIÓN TRYHARD DE RAYLIB DESDE CÓDIGO FUENTE (método de clonar y compilar)
# ==============================================================================
if pkg-config --exists raylib || [ -f /usr/local/lib/libraylib.a ] || [ -f /usr/lib/libraylib.so ]; then
    echo -e "${VERDE}[+] Raylib ya se encuentra instalado en el sistema.${RESET}"
else
    echo -e "${AZUL}[*] Instalando dependencias de Raylib y clonando repositorio oficial...${RESET}"
    if command -v xbps-install &> /dev/null; then
        sudo xbps-install -y mesa-libGL-devel alsa-lib-devel libudev-devel libxrandr-devel libxi-devel libxcursor-devel libxinerama-devel
    elif command -v pacman &> /dev/null; then
        sudo pacman -S --needed --noconfirm mesa libglvnd alsa-lib libxi libxcursor libxrandr libxinerama
    elif command -v apt &> /dev/null; then
        sudo apt install -y libgl1-mesa-dev libasound2-dev libxcursor-dev libxrandr-dev libxi-dev libxinerama-dev libspatialaudio-dev
    fi

    RAYLIB_TMP=$(mktemp -d)
    git clone https://github.com/raysan5/raylib.git "$RAYLIB_TMP/raylib"
    cd "$RAYLIB_TMP/raylib/src"
    echo -e "${AZUL}[*] Compilando Raylib estáticamente...${RESET}"
    make PLATFORM=PLATFORM_DESKTOP RAYLIB_LIBTYPE=STATIC -j$(nproc)
    echo -e "${AZUL}[*] Instalando Raylib en el sistema (/usr/local)...${RESET}"
    sudo make install
    cd - > /dev/null
    rm -rf "$RAYLIB_TMP"
    echo -e "${VERDE}[+] Raylib instalado con éxito.${RESET}"
fi

echo -e "${AZUL}[*] Iniciando compilación de nanoX...${RESET}"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"

mkdir -p "$BIN_DIR"
cd "$SRC_DIR"

echo -e "${AZUL}[*] Compilando minix (Window Manager)...${RESET}"
g++ main.cpp -o minix -lX11 -O3

echo -e "${AZUL}[*] Compilando runner (Lanzador de aplicaciones con Raylib)...${RESET}"
g++ runner.cpp -o runner -lraylib -lGL -lm -lpthread -ldl -lrt -lX11 -O3

echo -e "${AZUL}[*] Moviendo binarios y scripts a $BIN_DIR...${RESET}"
cp minix "$BIN_DIR/nanox-wm"
cp runner "$BIN_DIR/nanox-runner"
if [ -f "barra.sh" ]; then
    cp barra.sh "$BIN_DIR/nanox-bar.sh"
    chmod +x "$BIN_DIR/nanox-bar.sh"
fi

chmod +x "$BIN_DIR/nanox-wm"
chmod +x "$BIN_DIR/nanox-runner"

echo -e "${VERDE}[+] =======================================================${RESET}"
echo -e "${VERDE}[+] ¡Instalación y despliegue tryhard completados con éxito!${RESET}"
echo -e "${VERDE}[+] =======================================================${RESET}"
echo -e "${AZUL}Tus binarios están en:${RESET} $BIN_DIR"
echo -e "    - nanox-wm"
echo -e "    - nanox-runner"
echo -e "    - nanox-bar.sh"
echo -e ""
echo -e "${AMARILLO}Recuerda configurar tu ~/.xinitrc para iniciar nanox-wm con:${RESET}"
echo -e "    exec dbus-run-session $BIN_DIR/nanox-wm"
