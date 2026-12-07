# nanox

![](imagen.png)
![](imagen2.png)

Un Window Manager minimalista mixto (tiling y floating) para X11 escrito en C++, acompañado de una barra de estado personalizada.

## 1. Instalación de dependencias

El entorno fue desarrollado en Void Linux utilizando su gestor de paquetes (`xbps`). Si utilizas otra distribucion, adapta los comandos a tu respectivo gestor.

### Instalar X11 de desarrollo
```bash
sudo xbps-install -S libX11-devel
```

### Instalar lemonbar-xft
```bash
git clone https://github.com/KryptosLogic/lemonbar-xft.git
cd lemonbar-xft
make
sudo make install
cd ..
```

## 2. Compilación

Puedes compilar el proyecto utilizando el comando de compilación manual o mediante el Makefile provisto.

### Compilación manual (Window Manager)
```bash
g++ main.cpp -o minix -lX11 -O3
```

### Compilación usando Make
```bash
make
```

## 3. Instalación rápida con el script

Si prefieres automatizar el proceso de compilación y despliegue de los binarios hacia la carpeta local del usuario (`~/.local/bin`), puedes ejecutar el script de instalación:

```bash
chmod +x install.sh
./install.sh
```

## 4. Configuración y tutorial

Para iniciar el Window Manager al encender tu sesion grafica, debes configurarlo en tu archivo `~/.xinitrc`. El archivo debe verse similar a esto:

```bash
#!/bin/sh

# Flags recomendados para evitar lentitud
export GTK_USE_PORTAL=0
export QT_NO_PORTAL=1
export MOZ_X11_EGL=1
export XDG_DEACTIVE_PORTALS=1

# Iniciar la barra lemonbar
(sleep 1 && ~/.local/bin/nanox-bar.sh | lemonbar -p -n lemonbar -g 1366x15+0+0 -f "Monospace:size=9" | xargs -I {} sh -c "{} &") &

# Iniciar pulseaudio o servicios de sonido si se utilizan
pulseaudio -D &

# Arrancar el Window Manager
exec dbus-run-session ~/.local/bin/nanox-wm
```

## 5. Atajos de teclado

La tecla modificadora principal es Alt (Mod1Mask).

| Atajo | Acción |
| :--- | :--- |
| `Alt + Enter` / `Alt + t` | Abrir la terminal |
| `Alt + r` | Abrir el lanzador de aplicaciones |
| `Alt + c` | Cerrar la ventana activa |
| `Alt + f` | Alternar ventana entre modo flotante y tiling |
| `Alt + 1-9` | Cambiar de espacio de trabajo (workspace) |
| `Alt + Shift + 1-9` | Mover ventana actual a otro espacio de trabajo |
| `Alt + Flecha Arriba` | Subir volumen (+5%) |
| `Alt + Flecha Abajo` | Bajar volumen (-5%) |
| `Alt + m` | Mutear / desmutear el audio |

## 6. Detalles adicionales

### Atajos de sonido
Si utilizas otros controladores de audio como Pipewire con pactl, los comandos de volumen se gestionan mediante las siguientes líneas en el codigo fuente:

```cpp
if (keysym == XK_Up && (ev.xkey.state & Mod1Mask)) {
    ejecutar_comando("pactl", "set-sink-volume", "@DEFAULT_SINK@", "+5%");
}
else if (keysym == XK_Down && (ev.xkey.state & Mod1Mask)) {
    ejecutar_comando("pactl", "set-sink-volume", "@DEFAULT_SINK@", "-5%");
}
else if (keysym == XK_m && (ev.xkey.state & Mod1Mask)) {
    ejecutar_comando("pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle");
}
```
