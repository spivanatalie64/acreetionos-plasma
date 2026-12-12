# Calamares Configuration for Arch Linux (KDE Plasma Edition)

This repository contains a comprehensive Calamares configuration designed for Arch Linux installations with **KDE Plasma** integration. Calamares is a distribution-independent system installer framework that provides a clean, modern installation experience. This configuration has been ported to use KDE Plasma's Kirigami UI framework and Plasma theming, so the installer looks and feels like a native Plasma application.

## What We Do

This configuration package provides:

- **Complete Installation Framework**: Pre-configured modules for system installation, partitioning, user setup, and bootloader configuration
- **Arch Linux Optimization**: Specifically tailored settings and modules optimized for Arch Linux installations
- **KDE Plasma Integration**: QML branding ported to Kirigami with Plasma theme colors, matching the desktop look and feel
- **Customizable Installation Flow**: Modular configuration allowing for flexible installation workflows
- **Package Management Integration**: Seamless integration with pacman and AUR helpers
- **System Services Configuration**: Automated setup of essential system services and configurations

## Key Components

- **Installation Modules**: Located in `etc/calamares/modules/` - includes partition management, package installation, user configuration, and system setup
- **Main Configuration**: Primary Calamares settings in `etc/calamares/settings.conf`
- **Plasma Theme**: Located in `plasma/` - KDE Plasma desktop theme matching the Calamares branding (`metadata.desktop`, `colors`)
- **QML Branding**: Located in `etc/calamares/branding/AcreetionOS/` - Kirigami-based UI components with Plasma theme color bindings
- **Stylesheet**: `etc/calamares/branding/AcreetionOS/stylesheet.qss` - Plasma-styled Qt Widgets stylesheet
- **Custom Scripts**: Shell processes for specialized installation tasks and system configuration

## Features

- Automated partitioning and filesystem setup
- Package installation and dependency management
- User account creation and configuration
- Bootloader (GRUB) installation and configuration
- System services initialization
- Network configuration
- Localization and timezone setup
- KDE Plasma-styled installer UI (Kirigami QML components)
- AcreetionOS Plasma desktop theme (colors + metadata)

## KDE Plasma Port Details

### Plasma Theme (`plasma/`)

- `metadata.desktop` — Plasma theme metadata for the AcreetionOS theme
- `colors` — Plasma color scheme matching the Calamares branding:
  - Background: `#31313a` (sidebar background)
  - Alternate: `#ebe0c9` (sidebar current step / highlighted)
  - Foreground: `#ffffff` (text)
  - Link: `#4a90d9`
  - Positive: `#4caf50`, Negative: `#f44336`, Neutral: `#ff9800`

### QML Branding Updates

All QML branding files now use Kirigami components and bind to `Kirigami.Theme` colors:

- `calamares-navigation.qml` — Vertical navigation bar with Kirigami theming
- `calamares-sidebar.qml` — Horizontal progress step bar with Kirigami theming
- `about.qml` — About dialog using `Kirigami.ApplicationWindow`
- `show.qml` — Welcome slideshow with Plasma background overlay
- `finishedq.qml`, `usersq.qml`, `Offline.qml`, `Map.qml`, `Recommended.qml`, `Requirements.qml` — Already Kirigami-based, colors aligned with Plasma theme

### Stylesheet (`stylesheet.qss`)

Qt Widgets stylesheet updated with Plasma-friendly colors:
- Dark background (`#31313a`) with light text (`#FFFFFF`)
- Highlight color (`#ebe0c9`) for selected items
- Plasma-styled buttons, comboboxes, line edits, checkboxes, and scrollbars

## Usage

This configuration is designed to be integrated into Arch Linux-based distributions or custom installation media with KDE Plasma. The configuration files should be placed in the appropriate system directories during the build process of your installation media.

To apply the Plasma theme, copy the `plasma/` directory to `~/.local/share/plasma/look-and-feel/` or `/usr/share/plasma/look-and-feel/` and select "AcreetionOS" in Plasma System Settings > Appearance > Theme.

## Open Source

This project is open source and welcomes contributions from the community. Feel free to:

- Report issues and bugs
- Suggest improvements and new features
- Submit pull requests
- Fork and adapt for your own distributions

## License

This configuration is released under an open source license, making it freely available for use, modification, and distribution.

## Contributing

Contributions are welcome! Whether you're fixing bugs, adding new features, or improving documentation, your help makes this project better for everyone.

---

*This Calamares configuration helps make Arch Linux installation accessible and user-friendly while maintaining the flexibility and power that Arch users expect. The KDE Plasma port ensures the installer looks and feels like a native Plasma application.*
