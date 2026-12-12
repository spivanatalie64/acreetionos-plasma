# Makefile for Calamares Configuration (KDE Plasma Edition)
#
# This is a configuration package, not a compiled application.
# Targets install Calamares configuration files and the Plasma theme
# to the appropriate system directories.

PREFIX ?= /usr/local
ETCDIR = $(DESTDIR)$(PREFIX)/etc/calamares
PLASMA_DIR = $(DESTDIR)$(PREFIX)/share/plasma/look-and-feel/acreetionos

BRANDING_DIR = etc/calamares/branding/AcreetionOS
MODULES_DIR = etc/calamares/modules
QML_DIR = etc/calamares/qml
PLASMA_SRC = plasma

.PHONY: all install install-config install-plasma clean help

all:
	@echo "Calamares Configuration (KDE Plasma Edition) - no build required"
	@echo "Use 'make install' to install configuration files"

install: install-config install-plasma

install-config:
	@echo "Installing Calamares configuration to $(ETCDIR)"
	install -Dm644 etc/calamares/settings.conf $(ETCDIR)/settings.conf
	install -Dm644 etc/calamares/launch.sh $(ETCDIR)/launch.sh
	install -Dm644 etc/calamares/splash.png $(ETCDIR)/splash.png
	install -dm755 $(ETCDIR)/modules
	install -Dm644 $(MODULES_DIR)/* $(ETCDIR)/modules/
	install -dm755 $(ETCDIR)/branding/AcreetionOS
	install -Dm644 $(BRANDING_DIR)/* $(ETCDIR)/branding/AcreetionOS/
	install -dm755 $(ETCDIR)/qml/calamares/slideshow
	install -Dm644 $(QML_DIR)/calamares/slideshow/* $(ETCDIR)/qml/calamares/slideshow/

install-plasma:
	@echo "Installing AcreetionOS Plasma theme to $(PLASMA_DIR)"
	install -Dm644 $(PLASMA_SRC)/metadata.desktop $(PLASMA_DIR)/metadata.desktop
	install -Dm644 $(PLASMA_SRC)/colors $(PLASMA_DIR)/colors

clean:
	@echo "Nothing to clean (no build artifacts)"

help:
	@echo "Calamares Configuration (KDE Plasma Edition) - Installer"
	@echo ""
	@echo "Targets:"
	@echo "  make             - Show this help (no build required)"
	@echo "  make install     - Install Calamares config + Plasma theme to system"
	@echo "  make clean       - No-op (no build artifacts)"
	@echo ""
	@echo "Installation paths:"
	@echo "  Calamares config: $(PREFIX)/etc/calamares/"
	@echo "  Plasma theme:     $(PREFIX)/share/plasma/look-and-feel/acreetionos/"
	@echo ""
	@echo "Example:"
	@echo "  sudo make install PREFIX=/usr"
	@echo ""
	@echo "Then select 'AcreetionOS' in Plasma System Settings > Appearance > Theme."
