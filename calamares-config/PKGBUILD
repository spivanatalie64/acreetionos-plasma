# Maintainer: Natalie <natalie@acreetionos.org>
pkgname=acreetionos-calamares-config
pkgver=1.0.0
pkgrel=1
pkgdesc="AcreetionOS Calamares configuration with KDE Plasma integration"
arch=('any')
url="https://github.com/cobra3282000/calamares-config"
license=('GPL3')
depends=('calamares')
optdepends=('plasma-desktop: KDE Plasma desktop theme')
source=()
sha256sums=()

# NOTE: source files live in the repo directory ($startdir); makepkg is run
# from within this checkout so $startdir points at the working tree.

package() {
    # ── Calamares configuration (→ /etc/calamares) ──────────────────────
    install -dm755 "$pkgdir/etc/calamares"

    install -Dm644 "$startdir/etc/calamares/settings.conf" \
        "$pkgdir/etc/calamares/settings.conf"
    install -Dm644 "$startdir/etc/calamares/splash.png" \
        "$pkgdir/etc/calamares/splash.png"

    # Module configs (exclude .bak backups)
    install -dm755 "$pkgdir/etc/calamares/modules"
    find "$startdir/etc/calamares/modules" -type f ! -name '*.bak' \
        -exec install -Dm644 {} "$pkgdir/etc/calamares/modules/" \;

    # Branding (QML, stylesheet, images; exclude .bak + debug artifacts)
    install -dm755 "$pkgdir/etc/calamares/branding/AcreetionOS"
    find "$startdir/etc/calamares/branding/AcreetionOS" -type f \
        ! -name '*.bak' ! -name 'calamares-widget-tree' \
        -exec install -Dm644 {} "$pkgdir/etc/calamares/branding/AcreetionOS/" \;

    # Slideshow QML components
    install -dm755 "$pkgdir/etc/calamares/qml/calamares/slideshow"
    install -Dm644 "$startdir/etc/calamares/qml/calamares/slideshow/"* \
        "$pkgdir/etc/calamares/qml/calamares/slideshow/"

    # ── KDE Plasma desktop theme (→ /usr/share/plasma/look-and-feel) ──
    install -dm755 "$pkgdir/usr/share/plasma/look-and-feel/acreetionos"
    install -Dm644 "$startdir/plasma/metadata.desktop" \
        "$pkgdir/usr/share/plasma/look-and-feel/acreetionos/metadata.desktop"
    install -Dm644 "$startdir/plasma/colors" \
        "$pkgdir/usr/share/plasma/look-and-feel/acreetionos/colors"
}
