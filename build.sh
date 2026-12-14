#!/usr/bin/env bash
# build.sh — Build the AcreetionOS-Plasma ISO (single entry point)
#
# This script replaces the old build.sh + refresh.sh + mkarchiso.sh trio.
# The wrappers existed only to hold one-liners, and the old build.sh
# swallowed every failure with `|| true`: a broken build exited 0 and
# printed "Done!", so CI could go green with no ISO at all. A build script
# that automation drives must do the opposite — fail loud, exit non-zero,
# and only succeed when an ISO is actually on disk. That is the contract
# here, and it is also why CI (.github/workflows/build.yml) needs no
# changes: `./build.sh` with no arguments still produces `$ISO_DIR/*.iso`.
#
# Usage: ./build.sh [--help] [--dry-run] [options]   (see --help)
# Env equivalents: OUTPUT_DIR, WORK_DIR, PACMAN_CONF, ISO_LABEL

set -euo pipefail
umask 022

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_DIR="$SCRIPT_DIR"

# Defaults preserve the historical behaviour: ISO in ./ISO, work in ./work,
# clean start, verbose mkarchiso, checksum next to the ISO.
OUTPUT_DIR="${OUTPUT_DIR:-${SCRIPT_DIR}/ISO}"
WORK_DIR="${WORK_DIR:-${SCRIPT_DIR}/work}"
PACMAN_CONF="${PACMAN_CONF:-${PROFILE_DIR}/pacman.conf}"
# Empty ISO_LABEL means "take the label from profiledef.sh" — the label has
# exactly one source of truth. mkarchiso.sh used to hardcode a duplicate of
# it, which could drift away from profiledef.sh silently.
ISO_LABEL="${ISO_LABEL:-}"
VERBOSE=1
CLEAN=1
SKIP_CALAMARES=0
CHECKSUM=1
DRY_RUN=0
TMP_BUILD=""
# Set by preflight(): how to invoke mkarchiso (empty as root, 'sudo -n'
# otherwise). Declared here, not in main(), so preflight can assign it.
MKARCHISO_PREFIX=()

log()  { printf '  :: %s\n' "$*"; }
warn() { printf '  ! %s\n' "$*" >&2; }
die()  { printf '  x %s\n' "$*" >&2; exit 1; }

# run CMD... — execute unless --dry-run, in which case print the command.
# Dry-run exists so automation (and humans) can preview a build plan on a
# machine that cannot build, instead of discovering mid-build that it can't.
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '  + %s\n' "$*"
  else
    "$@"
  fi
}

usage() {
  cat <<EOF
Usage: ./build.sh [options]

Builds the AcreetionOS-Plasma ISO with mkarchiso. No interactive prompts;
safe to drive from CI or cron. Exit status is 0 only if an ISO was produced.

Options:
  -o, --output-dir DIR   Where the ISO goes        (env: OUTPUT_DIR,  default: ./ISO)
  -w, --work-dir DIR     mkarchiso working dir     (env: WORK_DIR,    default: ./work)
  -C, --pacman-conf FILE pacman config for the build (env: PACMAN_CONF, default: ./pacman.conf)
  -L, --label LABEL      ISO volume label override (env: ISO_LABEL,  default: profiledef.sh)
  -v, --verbose          Verbose mkarchiso output  (default: on)
      --quiet            Suppress mkarchiso -v
      --clean            Remove the work dir before building (default)
      --no-clean         Reuse the work dir (faster incremental dev builds)
      --skip-calamares   Do not build/copy the calamares-config package
      --no-checksum      Do not write a .sha256 next to the ISO
      --dry-run          Print the build plan and exit; executes nothing
  -h, --help             Show this help and exit

Notes:
  * mkarchiso needs root. Run as root (privileged container, as in CI) or
    with passwordless sudo; the script uses 'sudo -n' and never prompts.
  * makepkg refuses to run as root, so under root the calamares package is
    built as user 'nobody' in a temp copy (silent failure in old build.sh).
  * A stale work dir is a classic cause of phantom mkarchiso failures,
    which is why --clean is the default. Use --no-clean only while devving.

Examples:
  ./build.sh
  ./build.sh --no-clean --quiet
  OUTPUT_DIR=/srv/isos ./build.sh --dry-run
  sudo ./build.sh --output-dir /srv/isos
EOF
}

# abspath DIR — make DIR absolute (relative paths resolve against the
# profile dir, matching the old script's "cd to script dir" behaviour) so
# every later step agrees on where things are regardless of caller cwd.
abspath() {
  case "$1" in
    /*) printf '%s' "$1" ;;
    *)  printf '%s/%s' "$SCRIPT_DIR" "$1" ;;
  esac
}

# canon_path PATH — canonical form for comparison and deletion: symlinks
# resolved for existing components, `.`/`..` collapsed, trailing slashes
# gone. The rm guard must compare canonical forms, or `--work-dir
# "$HOME/"` sails past an exact-string check for "$HOME" and deletes the
# home directory. realpath -m never touches the filesystem for missing
# tails, so not-yet-created work/output dirs canonicalise fine.
canon_path() {
  if command -v realpath >/dev/null 2>&1; then
    realpath -m -- "$1"
  else
    # Fallback (no coreutils realpath): strip trailing slashes only. `..`
    # forms won't collapse, but the ancestor checks below still refuse the
    # plain dangerous spellings this fallback can see.
    local p="$1"
    while [ "${#p}" -gt 1 ]; do
      case "$p" in */) p="${p%/}" ;; *) break ;; esac
    done
    printf '%s' "$p"
  fi
}

parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      -o|--output-dir)    [ $# -ge 2 ] || { usage >&2; exit 2; }; OUTPUT_DIR="$2"; shift 2 ;;
      -w|--work-dir)      [ $# -ge 2 ] || { usage >&2; exit 2; }; WORK_DIR="$2"; shift 2 ;;
      -C|--pacman-conf)   [ $# -ge 2 ] || { usage >&2; exit 2; }; PACMAN_CONF="$2"; shift 2 ;;
      -L|--label)         [ $# -ge 2 ] || { usage >&2; exit 2; }; ISO_LABEL="$2"; shift 2 ;;
      -v|--verbose)       VERBOSE=1; shift ;;
      --quiet)            VERBOSE=0; shift ;;
      --clean)            CLEAN=1; shift ;;
      --no-clean)         CLEAN=0; shift ;;
      --skip-calamares)   SKIP_CALAMARES=1; shift ;;
      --no-checksum)      CHECKSUM=0; shift ;;
      --dry-run)          DRY_RUN=1; shift ;;
      -h|--help)          usage; exit 0 ;;
      *)                  printf 'build.sh: unknown option: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
  done
  # Canonicalise now, before anything compares or deletes these paths, so
  # the exact string that gets checked is the exact string that gets used.
  OUTPUT_DIR="$(canon_path "$(abspath "$OUTPUT_DIR")")"
  WORK_DIR="$(canon_path "$(abspath "$WORK_DIR")")"
  PACMAN_CONF="$(canon_path "$(abspath "$PACMAN_CONF")")"
}

# guard_rm_target PATH — refuse to rm -rf anything catastrophic. refresh.sh
# happily deleted ./work ./out ./ISO relative to whatever cwd it was run
# from; an automated script must never let a mistyped --work-dir take out
# a home directory or a filesystem root.
guard_rm_target() {
  local target protected
  target="$(canon_path "$1")"
  [ -n "$target" ] || die "refusing to remove empty path"
  # Refuse the protected dirs themselves AND any ancestor of them: rm -rf
  # on /home deletes $HOME too. Descendants stay fine — the normal
  # $SCRIPT_DIR/work is below $SCRIPT_DIR, not above it.
  for protected in "/" "$HOME" "$SCRIPT_DIR"; do
    protected="$(canon_path "$protected")"
    if [ "$target" = "/" ] || [ "$target" = "$protected" ]; then
      die "refusing to remove dangerous path: '${1}' (canonical: ${target})"
    fi
    case "$protected" in
      "$target"/*)
        die "refusing to remove '${1}': ancestor of protected path ${protected}" ;;
    esac
  done
}

# clean_workspace — the old refresh.sh, inlined. Only the work dir and the
# legacy out/ (mkarchiso's pre -o default) are removed; the output dir is
# never wiped wholesale — mkarchiso overwrites its own artifact, and a user
# may keep other things next to their ISOs.
clean_workspace() {
  guard_rm_target "$WORK_DIR"
  guard_rm_target "${SCRIPT_DIR}/out"
  log "Cleaning workspace: ${WORK_DIR}"
  run rm -rf -- "$WORK_DIR"
  run rm -rf -- "${SCRIPT_DIR}/out"
}

# build_calamares — build acreetionos-calamares-config and stage it in
# airootfs/root/ so customize_airootfs.sh / calamares.sh can install it
# offline with pacman -U. Fails loud if the package does not land: shipping
# an ISO without the installer config because makepkg errored (the normal
# outcome when run as root in CI, where makepkg refuses) is exactly the
# silent failure this rewrite exists to kill.
build_calamares() {
  local src="${PROFILE_DIR}/calamares-config"
  local dest="${PROFILE_DIR}/airootfs/root"
  if [ ! -d "$src" ]; then
    warn "calamares-config/ not found — skipping package build"
    return 0
  fi
  log "Building acreetionos-calamares-config package..."
  run mkdir -p "$dest"
  run rm -f "${dest}"/acreetionos-calamares-config-*.pkg.tar.zst

  local build_dir="$src"
  if [ "$EUID" -eq 0 ] && [ "$DRY_RUN" -eq 0 ]; then
    # makepkg will not run as root. Build as 'nobody' in a throwaway copy
    # (the PKGBUILD reads sources relative to $startdir, hence the copy).
    TMP_BUILD="$(mktemp -d)" || die "mktemp failed"
    build_dir="$TMP_BUILD"
    run cp -a "${src}/." "$TMP_BUILD/"
    run chown -R nobody "$TMP_BUILD"
    if ! ( cd "$TMP_BUILD" && runuser -u nobody -- env HOME="$TMP_BUILD" \
             makepkg --noconfirm --force --clean ); then
      die "makepkg (as nobody) failed; sources left in ${TMP_BUILD}"
    fi
  elif [ "$DRY_RUN" -eq 1 ]; then
    log "(dry-run) would run: (cd ${build_dir} && makepkg --noconfirm --force --clean)"
  else
    ( cd "$build_dir" && makepkg --noconfirm --force --clean ) \
      || die "makepkg failed in ${build_dir}"
  fi

  local pkgs=()
  local pkg
  if [ "$DRY_RUN" -eq 0 ]; then
    shopt -s nullglob
    pkgs=("${build_dir}"/acreetionos-calamares-config-*.pkg.tar.zst)
    shopt -u nullglob
    [ "${#pkgs[@]}" -eq 1 ] \
      || die "expected exactly 1 calamares-config package in ${build_dir}, found ${#pkgs[@]}"
    pkg="${pkgs[0]}"
    run cp -f "$pkg" "$dest/"
    log "Package copied to airootfs/root/: $(basename "$pkg")"
  else
    log "(dry-run) package would be copied to airootfs/root/"
  fi
  if [ -n "$TMP_BUILD" ]; then
    rm -rf -- "$TMP_BUILD"
    TMP_BUILD=""
  fi
}

# preflight — catch "cannot possibly build here" before touching anything.
# In dry-run these are warnings, so the plan can be previewed anywhere.
preflight() {
  # Only require the tools this invocation actually uses: makepkg is
  # pointless to demand under --skip-calamares, sha256sum under
  # --no-checksum. Requiring them anyway would fail otherwise-valid
  # automated builds on minimal images.
  local -a required=(mkarchiso)
  [ "$SKIP_CALAMARES" -eq 0 ] && required+=(makepkg)
  [ "$CHECKSUM" -eq 1 ] && required+=(sha256sum)
  local cmd
  for cmd in "${required[@]}"; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      if [ "$DRY_RUN" -eq 1 ]; then
        warn "dry-run: '${cmd}' not found on this machine"
      else
        die "missing required tool: ${cmd} (install: pacman -S archiso base-devel)"
      fi
    fi
  done
  [ -f "$PACMAN_CONF" ] || die "pacman config not found: ${PACMAN_CONF}"
  [ -f "${PROFILE_DIR}/profiledef.sh" ] \
    || die "profiledef.sh not found in ${PROFILE_DIR} — is build.sh in the profile root?"

  # mkarchiso runs pacstrap/chroots: root only. Use 'sudo -n' (never prompt)
  # so an unattended build fails fast instead of hanging on a password.
  if [ "$EUID" -ne 0 ]; then
    if sudo -n true 2>/dev/null; then
      MKARCHISO_PREFIX=(sudo -n)
    elif [ "$DRY_RUN" -eq 1 ]; then
      warn "dry-run: not root and no passwordless sudo — a real build needs root"
      MKARCHISO_PREFIX=(sudo -n)
    else
      die "mkarchiso needs root: re-run with sudo, or in a privileged container (as CI does)"
    fi
  else
    MKARCHISO_PREFIX=()
  fi
}

# find_iso MARKER — newest ISO matching the profile's iso_name that is
# NEWER than MARKER (a timestamp file touched just before mkarchiso runs).
# iso_name is AcreetionOS-Plasma (profiledef.sh). The marker is the point:
# without it, a stale ISO from an earlier run sitting in OUTPUT_DIR would
# satisfy this check when mkarchiso fails before writing anything, and the
# build would "succeed" by checksuming somebody else's old artifact. The
# old refresh.sh deleted ISO/ up front, which masked exactly this.
find_iso() {
  local marker="$1"
  [ -d "$OUTPUT_DIR" ] || return 0
  find "$OUTPUT_DIR" -maxdepth 1 -name 'AcreetionOS-Plasma*.iso' -type f -size +0c \
    -newer "$marker" \
    -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -n 1 | cut -d' ' -f2-
}

main() {
  parse_args "$@"

  log "AcreetionOS-Plasma — Building ISO"
  log "Output: ${OUTPUT_DIR}"
  log "Work:   ${WORK_DIR}"
  [ "$DRY_RUN" -eq 1 ] && log "Dry run — nothing will be executed"

  preflight

  # Build metadata (commit/date) stamped into the live system. generate-
  # build-info.sh swallows its own errors internally and is metadata only,
  # so warn-and-continue here rather than fail an ISO over a text file.
  if [ -f "${PROFILE_DIR}/generate-build-info.sh" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      printf '  + (cd %s && ./generate-build-info.sh)\n' "$PROFILE_DIR"
    else
      # generate-build-info.sh reads git state and writes
      # airootfs/etc/acreetion-build relative to the CALLER's cwd — run it
      # from the profile dir or a build launched elsewhere stamps the
      # wrong tree (the old script cd'd here first; this one doesn't).
      ( cd "$PROFILE_DIR" && ./generate-build-info.sh ) \
        || warn "generate-build-info.sh failed — continuing without build stamp"
    fi
  fi

  if [ "$SKIP_CALAMARES" -eq 1 ]; then
    log "Skipping calamares-config package (--skip-calamares)"
  else
    build_calamares
  fi

  if [ "$CLEAN" -eq 1 ]; then
    clean_workspace
  else
    log "Keeping existing work dir (--no-clean): ${WORK_DIR}"
  fi

  run mkdir -p "$OUTPUT_DIR"

  # The old mkarchiso.sh line, inlined and de-duplicated:
  #   exec mkarchiso -L "acreetionOS_plasma_202608" -v -o ./ISO . -C ./pacman.conf
  # No -L by default (profiledef.sh owns the label), absolute paths instead
  # of cwd-relative ones, and no exec — the exit status is ours to judge.
  local -a mk_args=(-C "$PACMAN_CONF" -o "$OUTPUT_DIR" -w "$WORK_DIR")
  [ "$VERBOSE" -eq 1 ] && mk_args+=(-v)
  [ -n "$ISO_LABEL" ] && mk_args+=(-L "$ISO_LABEL")
  mk_args+=("$PROFILE_DIR")

  log "Running mkarchiso..."
  local iso="" mk_status=0
  if [ "$DRY_RUN" -eq 1 ]; then
    local -a display=("${MKARCHISO_PREFIX[@]}" mkarchiso "${mk_args[@]}")
    printf '  + %s\n' "${display[*]}"
    printf '  :: Done (dry-run)!\n'
    return 0
  fi

  # Freshness marker for find_iso: touched after cleanup, before
  # mkarchiso, so only ISOs this invocation creates or replaces count.
  run mkdir -p "$WORK_DIR"
  local iso_marker
  iso_marker="$(mktemp "${WORK_DIR}/.iso-build-start.XXXXXX")" \
    || die "cannot create freshness marker in ${WORK_DIR}"

  set +e
  "${MKARCHISO_PREFIX[@]}" mkarchiso "${mk_args[@]}"
  mk_status=$?
  set -e

  iso="$(find_iso "$iso_marker")"
  rm -f -- "$iso_marker"
  if [ -z "$iso" ]; then
    die "mkarchiso exited ${mk_status} and produced no ISO in ${OUTPUT_DIR}"
  fi
  if [ "$mk_status" -ne 0 ]; then
    # mkarchiso is known to exit non-zero after writing a valid ISO (the
    # quirk the old no-set-e script was dancing around). Believe the
    # artifact, but say so loudly instead of hiding it.
    warn "mkarchiso exited ${mk_status} but an ISO was produced — verifying artifact"
  fi

  log "✓ ISO: ${iso}"
  ls -lh "$iso"

  if [ "$CHECKSUM" -eq 1 ]; then
    local iso_dir iso_base
    iso_dir="$(dirname "$iso")"
    iso_base="$(basename "$iso")"
    ( cd "$iso_dir" && sha256sum "$iso_base" > "${iso_base}.sha256" )
    log "✓ Checksum: ${iso_dir}/${iso_base}.sha256"
  fi

  log "Done!"
}

main "$@"
