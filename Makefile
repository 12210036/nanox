# ==============================================================================
# Makefile para nanoX (Window Manager minimalista para X11)
# ==============================================================================

CXX = g++
CXXFLAGS = -std=c++17 -O3 -Wall -Wextra
LDFLAGS = -lX11

# Directorio de destino para instalación local
PREFIX ?= $(HOME)/.local
BINDIR = $(PREFIX)/bin

TARGET = nanox
SRC = main.cpp

all: $(TARGET)

$(TARGET): $(SRC)
	$(CXX) $(CXXFLAGS) $(SRC) -o $(TARGET) $(LDFLAGS)

install: $(TARGET)
	mkdir -p $(BINDIR)
	cp $(TARGET) $(BINDIR)/nanox-wm
	@if [ -f barra.sh ]; then \
		cp barra.sh $(BINDIR)/nanox-bar.sh; \
		chmod +x $(BINDIR)/nanox-bar.sh; \
	fi
	chmod +x $(BINDIR)/nanox-wm
	@echo "¡Instalación completada! Binarios copiados a $(BINDIR)"

clean:
	rm -f $(TARGET)

.PHONY: all install clean
