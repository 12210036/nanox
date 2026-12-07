#!/usr/bin/env bash
set -e

VERDE="\033[1;32m"
AZUL="\033[1;34m"
AMARILLO="\033[1;33m"
RESET="\033[0m"

echo -e "${AZUL}[*] Instalando dependencias base y lemonbar...${RESET}"

if command -v xbps-install &> /dev/null; then
    sudo xbps-install -Syu || true
    sudo xbps-install -y libX11-devel git base-devel lemonbar-xft
elif command -v pacman &> /dev/null; then
    sudo pacman -Syu --noconfirm || true
    sudo pacman -S --needed --noconfirm libx11 base-devel git lemonbar
elif command -v apt &> /dev/null; then
    sudo apt update || true
    sudo apt install -y libx11-dev build-essential git lemonbar
fi

echo -e "${AZUL}[*] Iniciando compilación de nanoX (Window Manager)...${RESET}"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"

mkdir -p "$BIN_DIR"
cd "$SRC_DIR"

g++ -std=c++17 -O3 main.cpp -o nanox -lX11

echo -e "${AZUL}[*] Moviendo binarios y scripts a $BIN_DIR...${RESET}"
cp nanox "$BIN_DIR/nanox-wm"
if [ -f "barra.sh" ]; then
    cp barra.sh "$BIN_DIR/nanox-bar.sh"
    chmod +x "$BIN_DIR/nanox-bar.sh"
fi

chmod +x "$BIN_DIR/nanox-wm"

echo -e "${VERDE}[+] ¡Instalación completada con éxito en $BIN_DIR!${RESET}"
echo -e "${AMARILLO}Recuerda iniciar nanox-wm en tu ~/.xinitrc con:${RESET}"
echo -e "    exec dbus-run-session $BIN_DIR/nanox-wm"
