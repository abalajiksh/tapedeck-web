#!/usr/bin/env bash
# Tapedeck — install from the package repositories, on this machine.
#
#   bash -c "$(curl -fsSL https://tapedeck.cc/install/install.sh)"
#
# Adds the openSUSE Build Service repository for this distribution, checks
# its signing key against the fingerprint below, installs the `tapedeck`
# package, asks for the few settings the service needs, and starts it.
#
# Supported: Debian 13, Ubuntu 26.04, Fedora 43/44, openSUSE Tumbleweed and
# Leap 16.0, Arch Linux. Anything else: use the container image —
# https://tapedeck.cc/install/#docker
#
# Without a terminal (or with TAPEDECK_NONINTERACTIVE=1) nothing is asked and
# the settings come from the environment:
#
#   MUSICBRAINZ_CONTACT        required — an email address or URL
#   PUBLIC_URL                 the address people reach it at, if proxied
#   TRUST_PROXY                true behind a reverse proxy you control
#   TAPEDECK_SOURCE_NETWORKS   LAN ranges members' media servers live on
#   PORT                       default 8080
#   INSTALL_FFMPEG=0           the same as --no-ffmpeg
#
# ffmpeg (with libx264) is what exports a report Mixdown as video. On Debian,
# Ubuntu and Arch the distribution's own ffmpeg has it, so it is installed too
# unless you pass --no-ffmpeg. Fedora's and openSUSE's own builds leave x264
# out, so there it is not installed, and the script says how to add it.
#
# Re-running is safe: it upgrades the package and only writes settings it was
# given. `install.sh --update` upgrades and restarts, and asks nothing.
#
# Source: https://codeberg.org/abksh/tapedeck — this script is served from the
# tapedeck.cc repository. Read it before you run it; it is short.

set -Eeuo pipefail

BASE="https://download.opensuse.org/repositories/home:/abksh:/tapedeck"
# home:abksh's key — every repository of the project is signed with it. The
# same fingerprint is printed on https://tapedeck.cc/install/.
KEY_FPR="A61C52E4D6143F8B39BFC36A3DDBB9C7336FE66A"
ENV_FILE="/etc/tapedeck/tapedeck.env"

# ── Output ────────────────────────────────────────────────────────────────
if [[ -t 1 ]]; then
  BOLD=$'\e[1m'; DIM=$'\e[2m'; RED=$'\e[38;5;167m'; GRN=$'\e[38;5;108m'
  AMB=$'\e[38;5;179m'; CL=$'\e[0m'
else
  BOLD=''; DIM=''; RED=''; GRN=''; AMB=''; CL=''
fi
info() { printf ' %s◆%s %s\n' "$AMB" "$CL" "$*"; }
ok()   { printf ' %s✔%s %s\n' "$GRN" "$CL" "$*"; }
warn() { printf ' %s!%s %s\n' "$AMB" "$CL" "$*" >&2; }
die()  { printf ' %s✖ %s%s\n' "$RED" "$*" "$CL" >&2; exit 1; }
trap 'die "Stopped at line $LINENO: $BASH_COMMAND"' ERR

# ── Arguments ─────────────────────────────────────────────────────────────
MODE=install
for a in "$@"; do
  case "$a" in
    --update) MODE=update ;;
    --yes|-y) TAPEDECK_NONINTERACTIVE=1 ;;
    --no-ffmpeg) INSTALL_FFMPEG=0 ;;
    -h|--help) sed -n '2,33p' "$0" 2>/dev/null || true; exit 0 ;;
    *) die "Unknown option: $a (try --help)" ;;
  esac
done

[[ $EUID -eq 0 ]] || die "Run as root (sudo bash install.sh)."

# Prompts read the terminal, not stdin, so `curl … | bash` can still ask.
INTERACTIVE=0
if [[ "${TAPEDECK_NONINTERACTIVE:-0}" != 1 ]] && { exec 3</dev/tty; } 2>/dev/null; then
  INTERACTIVE=1
fi
ask() { # ask VAR "Question" "default"
  local __var="$1" __q="$2" __def="${3:-}" __ans
  if [[ -n "$__def" ]]; then
    printf ' %s?%s %s %s[%s]%s ' "$AMB" "$CL" "$__q" "$DIM" "$__def" "$CL"
  else
    printf ' %s?%s %s ' "$AMB" "$CL" "$__q"
  fi
  IFS= read -r __ans <&3 || __ans=""
  printf -v "$__var" '%s' "${__ans:-$__def}"
}

# ── Which repository ──────────────────────────────────────────────────────
[[ -r /etc/os-release ]] || die "No /etc/os-release — cannot tell which distribution this is."
# shellcheck disable=SC1091
. /etc/os-release
ARCH="$(uname -m)"
FAMILY=""; REPO=""
case "${ID:-}" in
  debian)
    [[ "${VERSION_ID:-}" == 13 ]] || die "Debian ${VERSION_ID:-?} is not built — only Debian 13. Its Rust is too old before that; use the container image."
    FAMILY=apt; REPO=Debian_13 ;;
  ubuntu)
    [[ "${VERSION_ID:-}" == 26.04 ]] || die "Ubuntu ${VERSION_ID:-?} is not built — only 26.04. Use the container image."
    [[ "$ARCH" == x86_64 ]] || die "Ubuntu 26.04 is built for amd64 only. On ARM, Debian 13 has an arm64 package."
    FAMILY=apt; REPO=xUbuntu_26.04 ;;
  fedora)
    case "${VERSION_ID:-}" in
      43|44) REPO="Fedora_${VERSION_ID}" ;;
      *) [[ "${REDHAT_SUPPORT_PRODUCT_VERSION:-}" == rawhide ]] && REPO=Fedora_Rawhide \
           || die "Fedora ${VERSION_ID:-?} is not built — 43, 44 and Rawhide are." ;;
    esac
    FAMILY=dnf ;;
  opensuse-tumbleweed)
    FAMILY=zypper
    [[ "$ARCH" == aarch64 ]] && REPO=openSUSE_Factory_ARM || REPO=openSUSE_Tumbleweed ;;
  opensuse-leap)
    [[ "${VERSION_ID:-}" == 16.0 ]] || die "Leap ${VERSION_ID:-?} is not built — only 16.0."
    FAMILY=zypper; REPO=16.0 ;;
  arch)
    [[ "$ARCH" == x86_64 ]] || die "Arch is built for x86_64 only."
    FAMILY=pacman; REPO=Arch ;;
  *)
    die "${PRETTY_NAME:-This distribution} has no Tapedeck package. Use the container image: https://tapedeck.cc/install/#docker" ;;
esac

# ── Helpers ───────────────────────────────────────────────────────────────
need() { command -v "$1" >/dev/null 2>&1; }

# Fail unless the key file at $1 is the one with KEY_FPR. A repository is only
# as trustworthy as the key it is pinned to, and a mirror or a proxy in the
# way could hand over another.
check_key() {
  local got
  got="$(gpg --show-keys --with-colons "$1" 2>/dev/null | awk -F: '$1=="fpr"{print $10; exit}')"
  [[ "$got" == "$KEY_FPR" ]] || die "Signing key fingerprint is '${got:-none}', expected $KEY_FPR. Not installing."
}

# Set KEY=value in the env file: replace the first `KEY=` or `# KEY=` line,
# or append. Values are written bare, as the package's own file does.
set_env() {
  local key="$1" val="$2"
  [[ "$val" != *$'\n'* ]] || die "$key must be one line."
  if grep -qE "^[#[:space:]]*${key}=" "$ENV_FILE"; then
    local tmp; tmp="$(mktemp)"
    awk -v k="$key" -v v="$val" '
      !done && $0 ~ "^[#[:space:]]*" k "=" { print k "=" v; done=1; next } { print }
    ' "$ENV_FILE" >"$tmp"
    cat "$tmp" >"$ENV_FILE"; rm -f "$tmp"
  else
    printf '%s=%s\n' "$key" "$val" >>"$ENV_FILE"
  fi
}
get_env() { { sed -nE "s/^${1}=(.*)$/\1/p" "$ENV_FILE" 2>/dev/null || true; } | tail -1; }

# The installed version, from the package manager. Never `tapedeck --version`:
# the binary takes no such flag, and any argument it does not know starts the
# server in the foreground.
pkg_version() {
  case "$FAMILY" in
    apt)        dpkg-query -W -f='${Version}' tapedeck 2>/dev/null ;;
    dnf|zypper) rpm -q --qf '%{VERSION}' tapedeck 2>/dev/null ;;
    pacman)     pacman -Q tapedeck 2>/dev/null | awk '{print $2}' ;;
  esac || true
}

# ── Update only ───────────────────────────────────────────────────────────
if [[ "$MODE" == update ]]; then
  info "Upgrading Tapedeck"
  case "$FAMILY" in
    apt)    apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --only-upgrade tapedeck ;;
    dnf)    dnf upgrade -y -q tapedeck ;;
    zypper) zypper -n -q refresh && zypper -n -q update tapedeck ;;
    pacman) pacman -Sy --noconfirm --needed tapedeck ;;
  esac
  systemctl restart tapedeck
  ok "Tapedeck $(pkg_version) is running."
  exit 0
fi

printf '\n %sTapedeck%s — installing from %s%s%s\n\n' "$BOLD" "$CL" "$DIM" "$REPO" "$CL"

# ── Repository and package ────────────────────────────────────────────────
case "$FAMILY" in
  apt)
    export DEBIAN_FRONTEND=noninteractive
    info "Installing what the repository setup needs"
    apt-get update -qq
    apt-get install -y -qq curl ca-certificates gnupg >/dev/null
    install -d -m 0755 /etc/apt/keyrings
    tmpkey="$(mktemp)"
    curl -fsSL "$BASE/$REPO/Release.key" -o "$tmpkey"
    check_key "$tmpkey"
    install -m 0644 "$tmpkey" /etc/apt/keyrings/tapedeck.asc; rm -f "$tmpkey"
    # Trusted for this one repository only, not dropped into trusted.gpg.d.
    echo "deb [signed-by=/etc/apt/keyrings/tapedeck.asc] $BASE/$REPO/ /" >/etc/apt/sources.list.d/tapedeck.list
    ok "Repository added, key $KEY_FPR"
    info "Installing the package"
    apt-get update -qq
    apt-get install -y -qq tapedeck >/dev/null
    ;;
  dnf)
    need gpg || dnf install -y -q gnupg2
    tmpkey="$(mktemp)"
    curl -fsSL "$BASE/$REPO/repodata/repomd.xml.key" -o "$tmpkey"
    check_key "$tmpkey"
    rpm --import "$tmpkey"; rm -f "$tmpkey"
    curl -fsSL "$BASE/$REPO/home:abksh:tapedeck.repo" -o /etc/yum.repos.d/tapedeck.repo
    ok "Repository added, key $KEY_FPR"
    info "Installing the package"
    dnf install -y -q tapedeck
    ;;
  zypper)
    need gpg || zypper -n -q install gpg2
    tmpkey="$(mktemp)"
    curl -fsSL "$BASE/$REPO/repodata/repomd.xml.key" -o "$tmpkey"
    check_key "$tmpkey"
    rpm --import "$tmpkey"; rm -f "$tmpkey"
    zypper -n -q removerepo tapedeck >/dev/null 2>&1 || true
    zypper -n -q addrepo -f "$BASE/$REPO/" tapedeck
    zypper -n -q refresh tapedeck
    ok "Repository added, key $KEY_FPR"
    info "Installing the package"
    zypper -n -q install tapedeck
    ;;
  pacman)
    # A keyring with no local master key cannot sign anything, and
    # --lsign-key below then fails. A desktop install made one at setup; a
    # fresh container or LXC template has none until --init.
    pacman-key --list-secret-keys 2>/dev/null | grep '^sec' >/dev/null || pacman-key --init >/dev/null 2>&1
    curl -fsSL "$BASE/$REPO/x86_64/home_abksh_tapedeck_Arch.key" | pacman-key --add - >/dev/null
    # --lsign-key with the fingerprint is what trusts it; the fetch above only
    # puts a key in the ring, and an impostor would not carry this one.
    pacman-key --lsign-key "$KEY_FPR" >/dev/null
    grep -q '^\[home_abksh_tapedeck_Arch\]' /etc/pacman.conf ||
      printf '\n[home_abksh_tapedeck_Arch]\nServer = %s/%s/$arch\n' "$BASE" "$REPO" >>/etc/pacman.conf
    ok "Repository added, key $KEY_FPR"
    info "Installing the package"
    pacman -Sy --noconfirm --needed tapedeck >/dev/null
    ;;
esac
ok "Installed tapedeck $(pkg_version)"

# ── ffmpeg, for exporting report Mixdowns as video ────────────────────────
# Tapedeck asks once, at startup, for an ffmpeg whose encoders include libx264
# (report_video.rs); without one a Mixdown plays in the browser and offers no
# video. Never fatal: Tapedeck runs the same either way.
#
# `grep >/dev/null`, not `grep -q`: -q stops reading at the first match, ffmpeg
# then dies of SIGPIPE, and under pipefail that reads as "not found".
ffmpeg_x264() { need ffmpeg && ffmpeg -hide_banner -encoders 2>/dev/null | grep libx264 >/dev/null; }
FFMPEG_STATE=on
case "$FAMILY" in
  apt|pacman)
    if [[ "${INSTALL_FFMPEG:-1}" == 0 ]]; then
      ffmpeg_x264 || FFMPEG_STATE=skipped
    elif ffmpeg_x264; then
      ok "ffmpeg is already here, with libx264"
    else
      info "Installing ffmpeg, for exporting report Mixdowns as video"
      if [[ "$FAMILY" == apt ]]; then
        apt-get install -y -qq --no-install-recommends ffmpeg >/dev/null 2>&1 || true
      else
        pacman -S --noconfirm --needed ffmpeg >/dev/null 2>&1 || true
      fi
      if ffmpeg_x264; then ok "Installed ffmpeg"; else FFMPEG_STATE=failed; fi
    fi ;;
  dnf|zypper)
    # The distribution's own ffmpeg has no libx264 (ffmpeg-free on Fedora,
    # ffmpeg-N on openSUSE): installing it would change nothing. The build
    # that has it lives in RPM Fusion or Packman, a repository this script
    # does not add on the machine owner's behalf.
    ffmpeg_x264 || FFMPEG_STATE=missing ;;
esac

# ── Settings ──────────────────────────────────────────────────────────────
[[ -f "$ENV_FILE" ]] || { install -d -m 0755 /etc/tapedeck; : >"$ENV_FILE"; chmod 0640 "$ENV_FILE"; }

MB="${MUSICBRAINZ_CONTACT:-$(get_env MUSICBRAINZ_CONTACT)}"
PUB="${PUBLIC_URL:-}"
PROXY="${TRUST_PROXY:-}"
NETS="${TAPEDECK_SOURCE_NETWORKS:-}"
PORT_SET="${PORT:-}"

if [[ $INTERACTIVE == 1 ]]; then
  printf '\n %sA few settings.%s Everything else is in the web UI.\n\n' "$BOLD" "$CL"
  printf '   %sMusicBrainz and the Cover Art Archive refuse clients that do not say who\n' "$DIM"
  printf '   they are. An email address or a URL you can be reached at.%s\n' "$CL"
  while :; do
    ask MB "MusicBrainz contact:" "$MB"
    [[ "$MB" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ || "$MB" =~ ^https?://[^[:space:]]+$ ]] && break
    warn "That is neither an email address nor an http(s) URL."
  done
  printf '\n   %sOnly if it sits behind a reverse proxy (nginx, Caddy, a tunnel). Empty is fine.%s\n' "$DIM" "$CL"
  ask PUB "Public URL, e.g. https://tapedeck.example.com:" "$PUB"
  if [[ -n "$PUB" && -z "$PROXY" ]]; then PROXY=true; fi
  printf '\n   %sMembers'"'"' media servers on your LAN (Plex, Jellyfin…) need their range\n' "$DIM"
  printf '   allowed. An admin'"'"'s sources reach anywhere. Empty is fine.%s\n' "$CL"
  ask NETS "LAN ranges, e.g. 192.168.1.0/24:" "$NETS"
  ask PORT_SET "Port:" "${PORT_SET:-$(get_env PORT || true)}"
  PORT_SET="${PORT_SET:-8080}"
  printf '\n'
fi

[[ -n "$MB" ]] || warn "MUSICBRAINZ_CONTACT is not set — MusicBrainz and cover-art lookups stay off until it is ($ENV_FILE)."
[[ -n "$MB" ]] && set_env MUSICBRAINZ_CONTACT "$MB"
[[ -n "$PUB" ]] && set_env PUBLIC_URL "${PUB%/}"
[[ -n "$PROXY" ]] && set_env TRUST_PROXY "$PROXY"
[[ -n "$NETS" ]] && set_env TAPEDECK_SOURCE_NETWORKS "$NETS"
[[ -n "$PORT_SET" && "$PORT_SET" != 8080 ]] && set_env PORT "$PORT_SET"
ok "Settings written to $ENV_FILE"

# ── Start ─────────────────────────────────────────────────────────────────
info "Starting the service"
systemctl daemon-reload
systemctl enable --now tapedeck >/dev/null 2>&1
systemctl restart tapedeck
P="$(get_env PORT)"; P="${P:-8080}"
for _ in $(seq 1 60); do
  curl -fsS "http://127.0.0.1:${P}/health" >/dev/null 2>&1 && break
  sleep 1
done
curl -fsS "http://127.0.0.1:${P}/health" >/dev/null 2>&1 \
  || die "Tapedeck did not come up on port $P. See: journalctl -u tapedeck -n 50"
ok "Tapedeck is running"

IP="$( { hostname -I 2>/dev/null || ip -4 -o addr show scope global 2>/dev/null | awk '{sub(/\/.*/,"",$4); print $4}'; } | awk 'NR==1{print $1}' || true)"
URL="${PUB:-http://${IP:-localhost}:${P}}"
cat <<EOF

 ${BOLD}Open ${AMB}${URL%/}${CL}${BOLD} and create the admin account now.${CL}
 ${DIM}Until it exists, the setup page answers anyone who can reach the port.${CL}

   Settings   $ENV_FILE  (then: systemctl restart tapedeck)
   Data       /var/lib/tapedeck  — back up tapedeck.key with it
   Logs       journalctl -u tapedeck -f
   Update     bash -c "\$(curl -fsSL https://tapedeck.cc/install/install.sh)" -- --update
              or your package manager, with the rest of the system

EOF

# Last, so it is the thing left on the screen.
case "$FFMPEG_STATE" in
  skipped)
    printf ' %sVideo export is off%s (--no-ffmpeg): report Mixdowns play in the browser.\n' "$DIM" "$CL"
    printf ' %sTo turn it on later, install ffmpeg and run: systemctl restart tapedeck%s\n\n' "$DIM" "$CL" ;;
  failed)
    warn "ffmpeg could not be installed, so report Mixdowns cannot be exported as video."
    if [[ "$FAMILY" == apt ]]; then
      warn "On Ubuntu it is in 'universe': add-apt-repository universe && apt install ffmpeg"
    else
      warn "Try: pacman -S ffmpeg"
    fi
    warn "Then: systemctl restart tapedeck"
    printf '\n' >&2 ;;
  missing)
    if need ffmpeg; then
      warn "This ffmpeg has no libx264, so report Mixdowns cannot be exported as video."
    else
      warn "ffmpeg is not installed, so report Mixdowns cannot be exported as video."
    fi
    if [[ "$FAMILY" == dnf ]]; then
      warn "Fedora's own ffmpeg leaves x264 out. The full build is in RPM Fusion:"
      printf '     dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %%fedora).noarch.rpm\n' >&2
      printf '     dnf install --allowerasing ffmpeg\n' >&2
    else
      warn "openSUSE's own ffmpeg leaves x264 out. The full build is in Packman:"
      printf '     zypper install opi && opi codecs\n' >&2
    fi
    printf '     systemctl restart tapedeck\n\n' >&2 ;;
esac
