#!/usr/bin/env bash
# Tapedeck on Proxmox VE — a container, installed from the package repository.
#
#   bash -c "$(curl -fsSL https://tapedeck.cc/install/proxmox-setup.sh)"
#
# Run on the Proxmox host as root. It creates an unprivileged Ubuntu 26.04 LXC
# (Debian 13 where Ubuntu is not available, or on ARM), installs Tapedeck in it
# from the openSUSE Build Service with https://tapedeck.cc/install/install.sh,
# asks for the settings the service needs and starts it. Inside the container,
# `update` upgrades Tapedeck later.
#
# Every choice can be preset, which also skips the questions for it:
#
#   var_ctid  var_hostname  var_cpu  var_ram  var_disk  var_os (ubuntu|debian)
#   var_storage  var_template_storage  var_bridge  var_ip (dhcp | CIDR)  var_gw
#   var_ffmpeg (yes|no)   ffmpeg in the container, for exporting report
#                         Mixdowns as video. Yes unless the advanced settings
#                         or this say no.
#   MUSICBRAINZ_CONTACT  PUBLIC_URL  TRUST_PROXY  TAPEDECK_SOURCE_NETWORKS
#   TAPEDECK_DEFAULTS=1   take every default and ask only what has none
#
# Source: the tapedeck.cc repository. Read it before you run it.

set -Eeuo pipefail

APP="Tapedeck"
INSTALLER_URL="${TAPEDECK_INSTALLER_URL:-https://tapedeck.cc/install/install.sh}"

# ── Colours (Tapedeck's own: cream shell, red label, amber tape) ──────────
if [[ -t 1 ]]; then
  SHELL_C=$'\e[38;2;245;234;216m'; LABEL=$'\e[38;2;200;85;61m'; TAPE=$'\e[38;2;233;162;59m'
  ACC=$'\e[38;2;198;113;57m'; DIM=$'\e[2m'; BOLD=$'\e[1m'; GRN=$'\e[38;2;143;175;120m'
  RED=$'\e[38;2;200;85;61m'; CL=$'\e[0m'; HIDE=$'\e[?25l'; SHOW=$'\e[?25h'; CLR=$'\r\e[K'
else
  SHELL_C=''; LABEL=''; TAPE=''; ACC=''; DIM=''; BOLD=''; GRN=''; RED=''; CL=''; HIDE=''; SHOW=''; CLR=''
fi

header() {
  clear 2>/dev/null || true
  local i="               "   # centres the 34-wide cassette over the 65-wide name
  cat <<EOF
${SHELL_C}${i}╭────────────────────────────────╮
${i}│ ${LABEL}▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄${SHELL_C} │
${i}│    ╭──────────────────────╮    │
${i}│    │ ${TAPE}( ◉ )          (◉)${SHELL_C}   │    │
${i}│    ╰──────────────────────╯    │
${i}│                                │
${i}╰──────╱  ${TAPE}▬▬▬▬▬▬▬▬▬▬▬▬▬▬${SHELL_C}  ╲──────╯${CL}
${ACC}
████████╗ █████╗ ██████╗ ███████╗██████╗ ███████╗ ██████╗██╗  ██╗
╚══██╔══╝██╔══██╗██╔══██╗██╔════╝██╔══██╗██╔════╝██╔════╝██║ ██╔╝
   ██║   ███████║██████╔╝█████╗  ██║  ██║█████╗  ██║     █████╔╝
   ██║   ██╔══██║██╔═══╝ ██╔══╝  ██║  ██║██╔══╝  ██║     ██╔═██╗
   ██║   ██║  ██║██║     ███████╗██████╔╝███████╗╚██████╗██║  ██╗
   ╚═╝   ╚═╝  ╚═╝╚═╝     ╚══════╝╚═════╝ ╚══════╝ ╚═════╝╚═╝  ╚═╝${CL}
${DIM}          your listening, kept — a self-hosted music journal${CL}

EOF
}

# ── Messages, with a spinner while a step runs ────────────────────────────
SPIN_PID=""
spinner() {
  local frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏' n=0
  while :; do
    printf '%s %s%s%s %s' "$CLR" "$TAPE" "${frames:n++%${#frames}:1}" "$CL" "$1"
    sleep 0.1
  done
}
msg_info() {
  stop_spin
  if [[ -t 1 ]]; then printf '%s' "$HIDE"; spinner "$1" & SPIN_PID=$!; else printf ' … %s\n' "$1"; fi
}
stop_spin() {
  if [[ -n "$SPIN_PID" ]]; then kill "$SPIN_PID" 2>/dev/null || true; wait "$SPIN_PID" 2>/dev/null || true; SPIN_PID=""; printf '%s%s' "$CLR" "$SHOW"; fi
}
msg_ok()    { stop_spin; printf ' %s✔%s %s\n' "$GRN" "$CL" "$1"; }
msg_warn()  { stop_spin; printf ' %s!%s %s\n' "$TAPE" "$CL" "$1"; }
msg_error() { stop_spin; printf ' %s✖ %s%s\n' "$RED" "$1" "$CL" >&2; }
die()       { msg_error "$1"; exit 1; }

CTID_MADE=""
on_error() {
  local line="$1" cmd="$2"
  msg_error "Stopped at line $line: $cmd"
  if [[ -n "$CTID_MADE" ]]; then
    printf '   The container %s was left in place to look into: %spct enter %s%s\n' \
      "$CTID_MADE" "$BOLD" "$CTID_MADE" "$CL"
    printf '   Remove it with: %spct stop %s; pct destroy %s%s\n' "$BOLD" "$CTID_MADE" "$CTID_MADE" "$CL"
  fi
}
trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR
trap 'stop_spin; printf "%s" "$SHOW"' EXIT
trap 'stop_spin; printf "\n"; die "Cancelled."' INT

# ── Preflight ─────────────────────────────────────────────────────────────
header
[[ $EUID -eq 0 ]] || die "Run this on the Proxmox host as root."
command -v pveversion >/dev/null 2>&1 || die "This is not a Proxmox VE host (no pveversion). On any other Linux, use install.sh."
PVE_MAJOR="$(pveversion | sed -nE 's#^pve-manager/([0-9]+).*#\1#p')"
[[ "${PVE_MAJOR:-0}" -ge 8 ]] || die "Proxmox VE 8 or newer is needed (this is $(pveversion | cut -d/ -f2))."
command -v whiptail >/dev/null 2>&1 || die "whiptail is missing (apt install whiptail)."
HOST_ARCH="$(dpkg --print-architecture 2>/dev/null || uname -m)"

WT_TITLE="Tapedeck · Proxmox VE"
yesno()   { whiptail --backtitle "$WT_TITLE" --title "$1" --yesno "$2" 12 72; }
input()   { whiptail --backtitle "$WT_TITLE" --title "$1" --inputbox "$2" 13 72 "${3:-}" 3>&1 1>&2 2>&3; }

# ── Defaults ──────────────────────────────────────────────────────────────
CTID="${var_ctid:-$(pvesh get /cluster/nextid)}"
HN="${var_hostname:-tapedeck}"
CPU="${var_cpu:-2}"
RAM="${var_ram:-1024}"     # MB. The public demo runs in 512; imports and reports like more.
DISK="${var_disk:-8}"      # GB
OS="${var_os:-ubuntu}"
BRG="${var_bridge:-vmbr0}"
NET="${var_ip:-dhcp}"
GW="${var_gw:-}"
FFMPEG="${var_ffmpeg:-yes}"
[[ "$HOST_ARCH" == amd64 || "$HOST_ARCH" == x86_64 ]] || OS=debian   # Ubuntu 26.04 is amd64-only on OBS

if [[ "${TAPEDECK_DEFAULTS:-0}" != 1 ]]; then
  if ! yesno "Settings" "Create the container with the default settings?\n\n  ID ${CTID} · ${HN} · ${CPU} cores · ${RAM} MB · ${DISK} GB\n  ${OS^} · ${BRG} · ${NET} · ffmpeg ${FFMPEG}\n\nNo opens the advanced settings."; then
    CTID="$(input "Container ID" "Container ID:" "$CTID")" || die "Cancelled."
    HN="$(input "Hostname" "Hostname:" "$HN")" || die "Cancelled."
    CPU="$(input "CPU" "CPU cores:" "$CPU")" || die "Cancelled."
    RAM="$(input "Memory" "Memory, in MB:" "$RAM")" || die "Cancelled."
    DISK="$(input "Disk" "Disk size, in GB:" "$DISK")" || die "Cancelled."
    if [[ "$HOST_ARCH" == amd64 || "$HOST_ARCH" == x86_64 ]]; then
      OS="$(whiptail --backtitle "$WT_TITLE" --title "Distribution" --radiolist "Container OS:" 12 60 2 \
        ubuntu "Ubuntu 26.04" "$([[ $OS == ubuntu ]] && echo ON || echo OFF)" \
        debian "Debian 13"    "$([[ $OS == debian ]] && echo ON || echo OFF)" 3>&1 1>&2 2>&3)" || die "Cancelled."
    fi
    BRG="$(input "Network" "Bridge:" "$BRG")" || die "Cancelled."
    NET="$(input "Network" "IPv4: dhcp, or an address with its prefix (192.168.1.50/24):" "$NET")" || die "Cancelled."
    if [[ "$NET" != dhcp ]]; then GW="$(input "Network" "Gateway:" "$GW")" || die "Cancelled."; fi
    # whiptail --defaultno makes No the highlighted button, so the default
    # answer is always the current value.
    if whiptail --backtitle "$WT_TITLE" --title "ffmpeg" $([[ $FFMPEG == no ]] && echo --defaultno) --yesno \
      "Install ffmpeg in the container?\n\nIt is what exports a report Mixdown as a video. Without it a Mixdown still plays in the browser; it just cannot be downloaded.\n\nAbout 450 MB of disk." 13 72; then
      FFMPEG=yes
    else
      FFMPEG=no
    fi
  fi
fi
[[ "$FFMPEG" == yes || "$FFMPEG" == no ]] || die "var_ffmpeg must be yes or no."

[[ "$CTID" =~ ^[0-9]+$ ]] || die "Container ID must be a number."
if pct status "$CTID" >/dev/null 2>&1 || qm status "$CTID" >/dev/null 2>&1; then die "ID $CTID is already in use."; fi
[[ "$CPU" =~ ^[0-9]+$ && "$RAM" =~ ^[0-9]+$ && "$DISK" =~ ^[0-9]+$ ]] || die "CPU, memory and disk must be numbers."
[[ "$NET" == dhcp || "$NET" =~ ^[0-9.]+/[0-9]+$ ]] || die "IPv4 must be dhcp or an address with a prefix, like 192.168.1.50/24."

# ── Tapedeck's own settings ───────────────────────────────────────────────
MB="${MUSICBRAINZ_CONTACT:-}"
while [[ ! "$MB" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ && ! "$MB" =~ ^https?://[^[:space:]]+$ ]]; do
  MB="$(input "MusicBrainz contact" "MusicBrainz and the Cover Art Archive refuse clients that do not say who they are.\n\nAn email address or a URL you can be reached at:" "$MB")" || die "Cancelled."
done
PUB="${PUBLIC_URL-__ask__}"
if [[ "$PUB" == __ask__ ]]; then
  PUB="$(input "Public URL" "Only if it will sit behind a reverse proxy or a tunnel (nginx, Caddy, Cloudflare). Leave empty otherwise.\n\nPublic URL, e.g. https://tapedeck.example.com:" "")" || die "Cancelled."
fi
PROXY="${TRUST_PROXY:-}"
[[ -n "$PUB" && -z "$PROXY" ]] && PROXY=true
NETS="${TAPEDECK_SOURCE_NETWORKS-__ask__}"
if [[ "$NETS" == __ask__ ]]; then
  NETS="$(input "Media servers on your LAN" "Members' media servers on your LAN (Plex, Jellyfin, Navidrome) need their range allowed. An admin's sources reach anywhere.\n\nLAN ranges, comma-separated, or empty:" "")" || die "Cancelled."
fi

# ── Storage ───────────────────────────────────────────────────────────────
pick_storage() { # pick_storage <content> <title> <preset>
  local content="$1" title="$2" preset="$3"
  [[ -n "$preset" ]] && { echo "$preset"; return; }
  local -a rows=()
  while read -r name type _ total used avail _; do
    [[ "$name" == Name ]] && continue
    rows+=("$name" "$(printf '%-10s %6s GB free' "$type" "$((avail / 1048576))")" OFF)
  done < <(pvesm status -content "$content" 2>/dev/null)
  [[ ${#rows[@]} -gt 0 ]] || die "No storage on this host holds '$content'."
  if [[ ${#rows[@]} -eq 3 ]]; then echo "${rows[0]}"; return; fi
  rows[2]=ON
  whiptail --backtitle "$WT_TITLE" --title "$title" --radiolist "Where should it go?" 16 66 6 "${rows[@]}" 3>&1 1>&2 2>&3 || die "Cancelled."
}
STORAGE="$(pick_storage rootdir "Container storage" "${var_storage:-}")"
TSTORAGE="$(pick_storage vztmpl "Template storage" "${var_template_storage:-}")"
msg_ok "Storage: ${STORAGE} for the container, ${TSTORAGE} for the template"

# ── Template ──────────────────────────────────────────────────────────────
msg_info "Finding the ${OS^} template"
pveam update >/dev/null 2>&1 || true
case "$OS" in
  ubuntu) PATTERN='^ubuntu-26\.04-standard_.*_amd64\.tar\.(zst|xz|gz)$'; OSTYPE=ubuntu ;;
  *)      PATTERN="^debian-13-standard_.*_${HOST_ARCH/x86_64/amd64}\.tar\.(zst|xz|gz)$"; OSTYPE=debian ;;
esac
TEMPLATE="$(pveam available --section system 2>/dev/null | awk '{print $2}' | grep -E "$PATTERN" | sort -V | tail -1 || true)"
if [[ -z "$TEMPLATE" && "$OS" == ubuntu ]]; then
  msg_warn "No Ubuntu 26.04 template on this host's list — using Debian 13"
  OS=debian; OSTYPE=debian
  TEMPLATE="$(pveam available --section system 2>/dev/null | awk '{print $2}' | grep -E '^debian-13-standard_.*_amd64\.tar\.(zst|xz|gz)$' | sort -V | tail -1 || true)"
fi
[[ -n "$TEMPLATE" ]] || die "No suitable template found (pveam available --section system)."
if ! pveam list "$TSTORAGE" 2>/dev/null | grep -q "$TEMPLATE"; then
  msg_info "Downloading ${TEMPLATE}"
  pveam download "$TSTORAGE" "$TEMPLATE" >/dev/null
fi
msg_ok "Template: ${TEMPLATE}"

# ── Container ─────────────────────────────────────────────────────────────
NET0="name=eth0,bridge=${BRG},ip=${NET}"
[[ "$NET" != dhcp && -n "$GW" ]] && NET0+=",gw=${GW}"
DESC="<div align='center'><a href='https://tapedeck.cc'><img src='https://tapedeck.cc/favicon.svg' width='64'/></a>
<h2>Tapedeck</h2><p>A self-hosted music journal.</p>
<p><a href='https://tapedeck.cc/install/'>Install guide</a> · <a href='https://codeberg.org/abksh/tapedeck'>Source</a></p>
<p>Inside the container: <code>update</code> upgrades it. Settings: <code>/etc/tapedeck/tapedeck.env</code></p></div>"

msg_info "Creating container ${CTID}"
pct create "$CTID" "${TSTORAGE}:vztmpl/${TEMPLATE}" \
  --hostname "$HN" --ostype "$OSTYPE" \
  --cores "$CPU" --memory "$RAM" --swap 512 \
  --rootfs "${STORAGE}:${DISK}" \
  --net0 "$NET0" \
  --unprivileged 1 --features nesting=1 \
  --onboot 1 --timezone host --tags tapedeck \
  --description "$DESC" >/dev/null
CTID_MADE="$CTID"
msg_ok "Created container ${CTID} (${HN})"

msg_info "Starting it"
pct start "$CTID"
for _ in $(seq 1 60); do
  pct exec "$CTID" -- getent hosts download.opensuse.org >/dev/null 2>&1 && break
  sleep 1
done
pct exec "$CTID" -- getent hosts download.opensuse.org >/dev/null 2>&1 \
  || die "The container has no network after 60 s — check the bridge and DHCP."
msg_ok "Network is up"

msg_info "Updating the container"
pct exec "$CTID" -- bash -c 'export DEBIAN_FRONTEND=noninteractive; apt-get update -qq && apt-get -y -qq dist-upgrade >/dev/null && apt-get install -y -qq curl ca-certificates >/dev/null'
msg_ok "Container up to date"

# ── Tapedeck ──────────────────────────────────────────────────────────────
msg_info "Fetching the installer"
TMP="$(mktemp)"
curl -fsSL "$INSTALLER_URL" -o "$TMP"
bash -n "$TMP" || die "The installer at $INSTALLER_URL is not a valid script."
pct push "$CTID" "$TMP" /usr/local/sbin/tapedeck-install --perms 0755
rm -f "$TMP"
msg_ok "Installer in place"

msg_info "Installing Tapedeck (this takes a minute)"
pct exec "$CTID" -- env \
  TAPEDECK_NONINTERACTIVE=1 INSTALL_FFMPEG="$([[ $FFMPEG == yes ]] && echo 1 || echo 0)" \
  MUSICBRAINZ_CONTACT="$MB" PUBLIC_URL="$PUB" TRUST_PROXY="$PROXY" TAPEDECK_SOURCE_NETWORKS="$NETS" \
  /usr/local/sbin/tapedeck-install >/tmp/tapedeck-install-"$CTID".log 2>&1 \
  || { msg_error "Installing failed — the log is /tmp/tapedeck-install-${CTID}.log"; tail -n 15 /tmp/tapedeck-install-"$CTID".log >&2; exit 1; }
msg_ok "Tapedeck installed and running"
if [[ "$FFMPEG" == yes ]]; then
  # The installer never fails over ffmpeg, so whether it arrived is asked here.
  if pct exec "$CTID" -- bash -c 'ffmpeg -hide_banner -encoders 2>/dev/null | grep libx264 >/dev/null'; then
    msg_ok "ffmpeg installed: report Mixdowns can be exported as video"
  else
    msg_warn "ffmpeg could not be installed — Mixdowns play in the browser only. Log: /tmp/tapedeck-install-${CTID}.log"
  fi
fi

# `update` inside the container, as the community helper scripts do.
pct exec "$CTID" -- bash -c 'cat >/usr/bin/update <<"UPD"
#!/usr/bin/env bash
exec /usr/local/sbin/tapedeck-install --update
UPD
chmod 0755 /usr/bin/update'
msg_ok "Added the 'update' command"

IP="$(pct exec "$CTID" -- bash -c "hostname -I | awk '{print \$1}'" 2>/dev/null || true)"
URL="${PUB:-http://${IP:-<container-ip>}:8080}"

printf '\n %s%s is ready.%s\n\n' "$BOLD" "$APP" "$CL"
printf '   Open  %s%s%s  and %screate the admin account now%s —\n' "$TAPE" "${URL%/}" "$CL" "$BOLD" "$CL"
printf '   %suntil it exists, the setup page answers anyone who can reach it.%s\n\n' "$DIM" "$CL"
printf '   Container  %s (%s)\n' "$CTID" "$HN"
printf '   Shell      pct enter %s\n' "$CTID"
printf '   Update     run %supdate%s inside the container\n' "$BOLD" "$CL"
printf '   Settings   /etc/tapedeck/tapedeck.env, then systemctl restart tapedeck\n'
printf '   Back up    /var/lib/tapedeck — tapedeck.key above all\n'
[[ "$FFMPEG" == no ]] && printf '   Video      off (no ffmpeg); to add it: apt install ffmpeg, then systemctl restart tapedeck\n'
printf '\n'
