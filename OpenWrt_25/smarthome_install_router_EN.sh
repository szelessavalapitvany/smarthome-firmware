#!/bin/sh
# Szelessav SmartHome OpenWrt installer v30 (English)
#
# Normal installation only.
# Active extroot: installation refused.
# Minimum OpenWrt for SmartHome: 25.12.0.
# Maximum OpenWrt major version: 25.
# Older OpenWrt: offer upgrade to latest stable 25.x.x.
# USB disk is ERASED without further confirmation.
#
# v30: Solplanet, Fronius and Huawei plugins; Huawei Python dependencies.
# v29: restrict OpenWrt upgrades and installations to major version 25.
# v28: install ipdns.hu DDNS provider after Network+ setup.
# v27: optional Zigbee. At the start the installer assesses the hardware
#      (RAM, CPU), prints whether Zigbee is recommended and asks.
#      --zigbee / --no-zigbee for unattended use; the choice is kept
#      across the reboots. --add-zigbee adds it to a finished install.
# v26: shallow, low-memory git clones (fixes 'invalid index-pack output').
#      OpenWrt native cryptography/cffi (apk) accepted despite stable9
#      cryptography<=40.0.2 cap (Raspberry Pi-only pin; zigpy has no cap).
#      The cap is also removed from the plugin's constraints.txt, because
#      the plugin re-checks it at every start and refuses to run.
# v25: obey ALL stable9 constraints including charset-normalizer/jsonschema.
# v24: Zigbee Python modules and procd env; strict verification.
# v23: sysupgrade started with exec, no false error afterwards.
# v22: fixed firmware profile and filename selection.
# v21: curl/wget fallback for stock OpenWrt.
# v20: procd + rc.local resume, batched packages.

set -eu

STATE=/etc/smarthome-installer
SCRIPT=$STATE/install.sh
STATUS=$STATE/status
INIT=/etc/init.d/smarthome-installer
LOG=$STATE/install.log

FW=https://raw.githubusercontent.com/szelessavalapitvany/smarthome-firmware/main/OpenWrt_25
RAW=https://raw.githubusercontent.com/szelessavalapitvany
GIT=https://github.com/szelessavalapitvany

DOMPLUG=/etc/domoticz/plugins
DOMWEB=/usr/share/domoticz/www
VENV=/opt/smarthome/domoticz-venv

MNT=/tmp/smarthome-new-overlay
DATA=/tmp/smarthome-new-data

PKG=
LOCK=/tmp/smarthome-installer.active

# Zigbee choice (yes/no), kept across reboots. Missing file = yes
# (installations started with v26 or earlier).
ZIGBEE_FILE=$STATE/zigbee
ZIGBEE_ARG=

# Zigbee recommendation thresholds (MemTotal in MB, as the kernel reports
# it: a 256 MB router shows about 230-245 MB, a 512 MB one 480-500 MB).
ZB_RAM_MIN=200
ZB_RAM_GOOD=400
ZB_CPU_MIN=2

msg() {
    printf '\n[Installer] %s\n' "$*"
}

warn() {
    printf '\n[WARNING] %s\n' "$*" >&2
}

fail() {
    printf '\n[ERROR] %s\n' "$*" >&2
    exit 1
}

need() {
    command -v "$1" >/dev/null 2>&1 ||
        fail "Missing command: $1"
}

status() {
    cat "$STATUS" 2>/dev/null || echo uj
}

set_status() {
    mkdir -p "$STATE"
    echo "$1" > "$STATUS"
    sync
}

done_step() {
    [ -f "$STATE/step-$1.ok" ]
}

mark() {
    mkdir -p "$STATE"
    touch "$STATE/step-$1.ok"
}

step() {
    name=$1
    shift

    if done_step "$name"; then
        msg "Already done: $name"
    else
        "$@" || fail "Stage failed: $name"
        mark "$name"
    fi
}

# ==================================================
# Process lock
# ==================================================

acquire_lock() {
    if ! mkdir "$LOCK" 2>/dev/null; then
        fail "Another installer process is already running"
    fi

    trap 'rmdir "$LOCK" 2>/dev/null || true' EXIT
}

# ==================================================
# Internal flash check
# ==================================================

require_internal() {
    typ=$(awk '$2=="/overlay" {print $3; exit}' /proc/mounts)

    case "$typ" in
        ubifs|jffs2)
            msg "Internal flash active: $typ"
            ;;
        *)
            fail "Installation is only possible from internal flash! Active /overlay: ${typ:-unknown}"
            ;;
    esac
}

# ==================================================
# OpenWrt detection
# ==================================================

check_os() {
    [ "$(id -u)" = 0 ] ||
        fail "Root privileges required"

    [ -r /etc/openwrt_release ] ||
        fail "Not an OpenWrt system"

    . /etc/openwrt_release

    VER=${DISTRIB_RELEASE%%-*}
    TARGET=$DISTRIB_TARGET

    case "$VER" in
        *[!0-9.]*|'')
            fail "Not a stable numeric OpenWrt version: $VER"
            ;;
    esac

    if [ "${VER%%.*}" -gt 25 ]; then
        fail "OpenWrt $VER is not supported. Maximum supported major version: 25."
    fi

    case "$TARGET" in
        */*) ;;
        *)
            fail "Missing TARGET/SUBTARGET"
            ;;
    esac

    if command -v apk >/dev/null 2>&1; then
        PKG=apk
    elif command -v opkg >/dev/null 2>&1; then
        PKG=opkg
    else
        fail "No package manager found"
    fi

    msg "OpenWrt $VER ($TARGET), package manager: $PKG"
}

# ==================================================
# Version comparison
# ==================================================

ver_ge() {
    awk -v a="$1" -v b="$2" '
        BEGIN {
            split(a,x,".")
            split(b,y,".")

            for (i=1;i<=3;i++) {
                if ((x[i]+0)>(y[i]+0)) exit 0
                if ((x[i]+0)<(y[i]+0)) exit 1
            }

            exit 0
        }
    '
}

# ==================================================
# Download: curl or wget
# ==================================================

fetch() {
    url=$1
    dest=$2
    tmp="${dest}.tmp"
    tries=0

    while [ "$tries" -lt 3 ]; do
        tries=$((tries+1))
        rm -f "$tmp"

        if command -v curl >/dev/null 2>&1; then
            if curl -fLsS \
                --connect-timeout 15 \
                --max-time 180 \
                "$url" \
                -o "$tmp" &&
                [ -s "$tmp" ]; then

                mv "$tmp" "$dest"
                return 0
            fi
        fi

        if command -v wget >/dev/null 2>&1; then
            if wget -q \
                -O "$tmp" \
                "$url" &&
                [ -s "$tmp" ]; then

                mv "$tmp" "$dest"
                return 0
            fi
        fi

        sleep 2
    done

    rm -f "$tmp"
    fail "Download failed: $url (curl/wget)"
}

# ==================================================
# Package management
# ==================================================

pkg_exec() {
    act=$1
    shift

    n=0
    out=/tmp/smarthome-pkg-$$.log

    while :; do
        n=$((n+1))

        if "$PKG" "$act" "$@" >"$out" 2>&1; then
            cat "$out"
            rm -f "$out"
            return 0
        fi

        cat "$out"

        if grep -Eiq \
            'Could not lock|Resource temporarily unavailable|database is locked|Unable to lock|Failed to lock' \
            "$out" &&
            [ "$n" -lt 60 ]; then

            msg "Package manager locked ($n/60)"
            sleep 5
        else
            rm -f "$out"
            return 1
        fi
    done
}

pkg_update() {
    pkg_exec update ||
        fail "Package list update failed"
}

pkg_add() {
    if [ "$PKG" = apk ]; then
        pkg_exec add "$@"
    else
        pkg_exec install "$@"
    fi
}

pkg_try() {
    pkg_add "$@" ||
        warn "Optional package not installed: $*"
}

# ==================================================
# Current stable OpenWrt release
# ==================================================

stable_release() {
    fetch \
        https://downloads.openwrt.org/releases/ \
        /tmp/smarthome-releases.html

    STABLE=$(grep -oE 'href="25\.[0-9]+\.[0-9]+/"' \
        /tmp/smarthome-releases.html |
        sed -E 's/href="([^/]+)\/"/\1/' |
        sort -t. -k1,1n -k2,2n -k3,3n |
        tail -n 1)

    [ -n "$STABLE" ] ||
        fail "No stable OpenWrt 25 release found"

    ver_ge "$STABLE" 25.12.0 ||
        fail "The stable release is too old: $STABLE"

    msg "Latest supported stable version: $STABLE"
}

# ==================================================
# Automatic continuation - procd
# ==================================================

write_resume_service() {
    cat > "$INIT" <<'EOS'
#!/bin/sh /etc/rc.common

USE_PROCD=1
START=98
STOP=12

start_service() {
    [ -r /etc/smarthome-installer/install.sh ] ||
        return 0

    case "$(cat /etc/smarthome-installer/status 2>/dev/null)" in
        firmware-varakozas|extroot-varakozas|telepites-folyamatban|networkplus-varakozas)
            ;;
        *)
            return 0
            ;;
    esac

    procd_open_instance

    procd_set_param command /bin/sh -c 'sleep 45; exec /bin/sh /etc/smarthome-installer/install.sh --resume >> /etc/smarthome-installer/install.log 2>&1'

    procd_set_param term_timeout 10

    procd_close_instance
}
EOS

    chmod 755 "$INIT"

    "$INIT" enable ||
        fail "Failed to enable the resume service"
}

# ==================================================
# Fallback automatic continuation
# ==================================================

install_fallback() {
    rc=/etc/rc.local

    [ -f "$rc" ] ||
        printf '#!/bin/sh\nexit 0\n' > "$rc"

    if ! grep -q '^# SZSMARTHOME-V23$' "$rc"; then
        sed -i '/^exit 0[[:space:]]*$/d' "$rc"

        cat >> "$rc" <<'EOS'
# SZSMARTHOME-V23
(
    sleep 100

    case "$(cat /etc/smarthome-installer/status 2>/dev/null)" in
        firmware-varakozas|extroot-varakozas|telepites-folyamatban|networkplus-varakozas)
            /bin/sh /etc/smarthome-installer/install.sh --resume >>/etc/smarthome-installer/install.log 2>&1
            ;;
    esac
) &
exit 0
EOS
    fi

    chmod 755 "$rc"
}

# ==================================================
# Firmware profile detection
# ==================================================

select_firmware() {
    BOARD=$(cat /tmp/sysinfo/board_name 2>/dev/null || true)

    [ -n "$BOARD" ] ||
        fail "Cannot identify board_name"

    case "$BOARD" in
        *[!a-zA-Z0-9,._-]*)
            fail "Invalid hardware identifier"
            ;;
    esac

    PROFILE=$(printf '%s' "$BOARD" | tr ',' '_')

    case "$PROFILE" in
        *[!a-zA-Z0-9._-]*|'')
            fail "Invalid firmware profile: $PROFILE"
            ;;
    esac

    msg "Router identifier: $BOARD"
    msg "Firmware profile: $PROFILE"

    base="https://downloads.openwrt.org/releases/$STABLE/targets/$TARGET"

    fetch \
        "$base/profiles.json" \
        /tmp/smarthome-profiles.json

    fetch \
        "$base/sha256sums" \
        /tmp/smarthome-sha256sums

    imgs=$(jsonfilter \
        -i /tmp/smarthome-profiles.json \
        -e "@.profiles['$PROFILE'].images[*].name" \
        2>/dev/null || true)

    selected=""
    count=0

    for f in $imgs; do
        case "$f" in
            *-sysupgrade.bin|*-sysupgrade.itb|*-sysupgrade.tar.gz)
                case "$f" in
                    *[!a-zA-Z0-9._-]*)
                        continue
                        ;;
                esac

                selected=$f
                count=$((count+1))
                ;;
        esac
    done

    if [ "$count" -ne 1 ]; then
        msg "Looking up firmware in the official SHA256 list"

        selected=$(awk -v profile="$PROFILE" '
            {
                f=$2
                sub(/^\*/, "", f)

                marker="-" profile "-"

                if (index(f,marker)>0 &&
                    f ~ /-sysupgrade\.(bin|itb|tar\.gz)$/) {
                    print f
                }
            }
        ' /tmp/smarthome-sha256sums)

        count=$(printf '%s\n' "$selected" |
            sed '/^$/d' |
            wc -l |
            tr -d ' ')
    fi

    [ "$count" -eq 1 ] ||
        fail "No single unambiguous sysupgrade firmware found for profile $PROFILE (matches: $count)"

    case "$selected" in
        *[!a-zA-Z0-9._-]*|'')
            fail "Invalid firmware file name: $selected"
            ;;
    esac

    target_file=$(printf '%s' "$TARGET" | tr '/' '-')

    case "$selected" in
        "openwrt-$STABLE-$target_file-$PROFILE-"*"-sysupgrade.bin"|"openwrt-$STABLE-$target_file-$PROFILE-"*"-sysupgrade.itb"|"openwrt-$STABLE-$target_file-$PROFILE-"*"-sysupgrade.tar.gz")
            ;;
        *)
            fail "Firmware name does not match the expected hardware: $selected"
            ;;
    esac

    expected=$(awk -v f="$selected" '
        {
            name=$2
            sub(/^\*/, "", name)

            if (name==f) {
                print $1
            }
        }
    ' /tmp/smarthome-sha256sums)

    [ -n "$expected" ] ||
        fail "SHA256 checksum not found: $selected"

    case "$expected" in
        *[!0-9a-fA-F]*|'')
            fail "Invalid SHA256 value"
            ;;
    esac

    [ "${#expected}" -eq 64 ] ||
        fail "Bad SHA256 checksum"

    msg "Firmware: $selected"

    fetch \
        "$base/$selected" \
        /tmp/smarthome-sysupgrade.bin

    actual=$(sha256sum /tmp/smarthome-sysupgrade.bin |
        awk '{print $1}')

    [ "$expected" = "$actual" ] ||
        fail "Firmware SHA256 verification failed"

    msg "Firmware SHA256: OK"
}

# ==================================================
# Firmware upgrade - v23
# ==================================================

firmware_upgrade() {
    stable_release
    select_firmware

    mkdir -p \
        "$STATE" \
        /tmp/smarthome-upgrade/etc/config \
        /tmp/smarthome-upgrade/etc/uci-defaults \
        /tmp/smarthome-upgrade/etc/smarthome-installer \
        /tmp/smarthome-upgrade/etc/init.d

    for file in network wireless dhcp firewall dropbear; do
        if [ -f "/etc/config/$file" ]; then
            cp -p \
                "/etc/config/$file" \
                "/tmp/smarthome-upgrade/etc/config/$file"
        fi
    done

    if [ -f /etc/shadow ]; then
        cp -p \
            /etc/shadow \
            /tmp/smarthome-upgrade/etc/shadow
    fi

    if [ -d /etc/dropbear ]; then
        cp -a \
            /etc/dropbear \
            /tmp/smarthome-upgrade/etc/dropbear
    fi

    if [ "$0" != "$SCRIPT" ]; then
        cp "$0" "$SCRIPT" ||
            fail "Cannot save the installer"
    fi

    chmod 755 "$SCRIPT"

    write_resume_service
    install_fallback

    echo "$STABLE" > "$STATE/target-version"

    set_status firmware-varakozas

    cp "$SCRIPT" \
        /tmp/smarthome-upgrade/etc/smarthome-installer/install.sh

    cp "$STATUS" \
        /tmp/smarthome-upgrade/etc/smarthome-installer/status

    cp "$INIT" \
        /tmp/smarthome-upgrade/etc/init.d/smarthome-installer

    cp /etc/rc.local \
        /tmp/smarthome-upgrade/etc/rc.local

    mkdir -p /tmp/smarthome-upgrade/etc/rc.d

    ln -sf \
        ../init.d/smarthome-installer \
        /tmp/smarthome-upgrade/etc/rc.d/S98smarthome-installer

    echo "$STABLE" \
        > /tmp/smarthome-upgrade/etc/smarthome-installer/target-version

    if [ -f "$ZIGBEE_FILE" ]; then
        cp "$ZIGBEE_FILE" \
            /tmp/smarthome-upgrade/etc/smarthome-installer/zigbee
    fi

    cat > /tmp/smarthome-upgrade/etc/uci-defaults/99-smarthome-v23 <<'EOS'
#!/bin/sh

[ -x /etc/init.d/smarthome-installer ] || exit 1

/etc/init.d/smarthome-installer enable || exit 1

exit 0
EOS

    chmod 755 \
        /tmp/smarthome-upgrade/etc/uci-defaults/99-smarthome-v23

    tar -C /tmp/smarthome-upgrade \
        -czf /tmp/smarthome-preserve.tar.gz etc ||
        fail "Firmware transfer archive error"

    tar -tzf \
        /tmp/smarthome-preserve.tar.gz >/dev/null ||
        fail "Bad transfer archive"

    msg "Checking firmware compatibility"

    sysupgrade -T \
        -f /tmp/smarthome-preserve.tar.gz \
        /tmp/smarthome-sysupgrade.bin ||
        fail "sysupgrade rejected the firmware"

    msg "Flashing firmware and rebooting: $STABLE"

    # v23:
    # sysupgrade terminates SSH connections.
    # exec replaces the installer process.
    # No further, misleading ERROR message.
    # Actual success is verified by the new system.

    sync

    exec sysupgrade \
        -f /tmp/smarthome-preserve.tar.gz \
        /tmp/smarthome-sysupgrade.bin
}

# ==================================================
# Version gate
# ==================================================

version_gate() {
    check_os
    require_internal
    zigbee_choose

    if ver_ge "$VER" 25.12.0; then
        [ "$PKG" = apk ] ||
            fail "OpenWrt 25.12.0 or later within major version 25 requires apk"

        return 0
    fi

    stable_release

    if ! ver_ge "$VER" 24.10.0; then
        warn "OpenWrt $VER: a direct upgrade from a pre-24.10 system to the latest stable release is not guaranteed."
        warn "Network settings may be lost, or the router may need recovery."
    fi

    printf '\n[Installer] Upgrade OpenWrt %s to the official stable release %s? (y/n): ' \
        "$VER" "$STABLE"

    IFS= read -r answer ||
        fail "No answer"

    case "$answer" in
        y|Y|yes|YES|Yes)
            firmware_upgrade
            ;;
        *)
            fail "Installation aborted; it cannot continue without a firmware upgrade"
            ;;
    esac
}

# ==================================================
# USB device discovery
# ==================================================

disk_mounts() {
    awk -v d="$1" '
        ($1==d ||
         (index($1,d)==1 &&
          substr($1,length(d)+1)~/^[0-9]+$/)) {
            print $1,$2
        }
    ' /proc/mounts
}

disk_swaps() {
    awk -v d="$1" '
        NR>1 &&
        ($1==d ||
         (index($1,d)==1 &&
          substr($1,length(d)+1)~/^[0-9]+$/)) {
            print $1
        }
    ' /proc/swaps
}

select_disk() {
    disks=""
    n=0

    for p in /sys/block/sd*; do
        [ -f "$p/size" ] || continue

        d=/dev/${p##*/}
        [ -b "$d" ] || continue

        n=$((n+1))
        disks="$disks $d"

        size=$(awk -v s="$(cat "$p/size")" \
            'BEGIN {printf "%.1f",s*512/1000000000}')

        printf '%s. %s (%s GB)\n' "$n" "$d" "$size"
    done

    [ "$n" -gt 0 ] ||
        fail "No USB drive found"

    if [ "$n" -eq 1 ]; then
        DISK=$(echo "$disks" | awk '{print $1}')
        msg "Drive selected automatically: $DISK"
    else
        printf 'Number of the drive to ERASE (1-%s): ' "$n"

        IFS= read -r ch ||
            fail "No selection"

        case "$ch" in
            ''|*[!0-9]*)
                fail "Invalid selection"
                ;;
        esac

        [ "$ch" -ge 1 ] &&
        [ "$ch" -le "$n" ] ||
            fail "Invalid number"

        i=0

        for d in $disks; do
            i=$((i+1))

            if [ "$i" -eq "$ch" ]; then
                DISK=$d
            fi
        done
    fi

    [ -b "$DISK" ] ||
        fail "The drive does not exist"

    disk_mounts "$DISK" |
        awk '$2!="/mnt" {bad=1} END{exit bad?1:0}' ||
        fail "Drive in use / system disk: $DISK"

    [ -z "$(disk_swaps "$DISK")" ] ||
        fail "Active swap: $DISK"

    [ "$(cat /sys/block/${DISK##*/}/size)" -ge 12582912 ] ||
        fail "At least 6 GiB is required"

    msg "The entire content of $DISK will be erased automatically!"
}

# ==================================================
# fstab
# ==================================================

clear_fstab() {
    while :; do
        section=""

        for s in $(uci -q show fstab |
            sed -n 's/^fstab\.\([^.=]*\)=mount$/\1/p'); do

            t=$(uci -q get "fstab.$s.target" || true)

            case "$t" in
                /overlay|/mnt)
                    section=$s
                    break
                    ;;
            esac
        done

        [ -n "$section" ] || break

        uci -q delete "fstab.$section" ||
            fail "fstab cleanup failed"
    done
}

configure_mounts() {
    clear_fstab

    uci set fstab.overlay=mount
    uci set "fstab.overlay.uuid=$1"
    uci set fstab.overlay.target=/overlay
    uci set fstab.overlay.enabled=1

    uci set fstab.data=mount
    uci set "fstab.data.uuid=$2"
    uci set fstab.data.target=/mnt
    uci set fstab.data.enabled=1

    uci -q get 'fstab.@global[0]' >/dev/null 2>&1 ||
        uci add fstab global >/dev/null

    uci set 'fstab.@global[0].delay_root=15'
    uci commit fstab
}

# ==================================================
# Extroot
# ==================================================

prepare_extroot() {
    check_os
    require_internal

    ver_ge "$VER" 25.12.0 ||
        fail "OpenWrt 25.12.0 or newer is required"

    [ "$PKG" = apk ] ||
        fail "apk package manager required"

    [ -d /overlay/upper ] ||
        fail "/overlay/upper is missing"

    [ "$(df -Pk /overlay | awk 'NR==2{print $4}')" -ge 5120 ] ||
        fail "At least 5 MiB of free internal flash is required"

    pkg_update

    pkg_add \
        block-mount \
        kmod-usb-storage \
        kmod-fs-ext4 \
        e2fsprogs \
        parted ||
        fail "Extroot package installation failed"

    for bin in mkfs.ext4 parted block cmp; do
        need "$bin"
    done

    (set -o pipefail) 2>/dev/null ||
        fail "Shell pipefail not supported"

    select_disk

    if [ -x /etc/init.d/blockd ]; then
        /etc/init.d/blockd stop ||
            fail "Failed to stop blockd"
    fi

    for mp in $(disk_mounts "$DISK" |
        awk '$2=="/mnt"{print $2}'); do

        umount "$mp" ||
            fail "Mount point in use: $mp"
    done

    [ -z "$(disk_mounts "$DISK")" ] ||
        fail "The disk is still mounted"

    mkdir -p "$STATE"

    if [ -f /etc/config/fstab ]; then
        cp -p \
            /etc/config/fstab \
            "$STATE/fstab.before-install"
    fi

    rm -f \
        "$STATE"/step-*.ok \
        "$STATE/database-initialized" \
        "$STATE/zigbee-error"

    clear_fstab
    uci commit fstab

    set_status elokeszites-folyamatban

    parted -s "$DISK" mklabel gpt ||
        fail "GPT error"

    parted -s "$DISK" \
        mkpart primary ext4 1MiB 4097MiB ||
        fail "First partition error"

    parted -s "$DISK" \
        mkpart primary ext4 4097MiB 100% ||
        fail "Second partition error"

    command -v partprobe >/dev/null 2>&1 &&
        partprobe "$DISK" || true

    sleep 3

    P1=${DISK}1
    P2=${DISK}2

    [ -b "$P1" ] &&
    [ -b "$P2" ] ||
        fail "The partitions did not appear"

    [ -z "$(disk_mounts "$DISK")" ] ||
        fail "Disk was remounted; not formatting"

    mkfs.ext4 -F -L szel-extroot "$P1" ||
        fail "Extroot format failed"

    [ -z "$(disk_mounts "$DISK")" ] ||
        fail "Disk was remounted during formatting"

    mkfs.ext4 -F -L szel-data "$P2" ||
        fail "Data partition format failed"

    [ -z "$(disk_mounts "$DISK")" ] ||
        fail "Disk was remounted after formatting"

    mkdir -p "$MNT" "$DATA"

    mount -t ext4 "$P1" "$MNT" ||
        fail "Extroot mount failed"

    mount -t ext4 "$P2" "$DATA" ||
        fail "Data mount failed"

    U1=$(block info "$P1" |
        sed -n 's/.*UUID="\([^"]*\)".*/\1/p' |
        head -n 1)

    U2=$(block info "$P2" |
        sed -n 's/.*UUID="\([^"]*\)".*/\1/p' |
        head -n 1)

    [ -n "$U1" ] &&
    [ -n "$U2" ] ||
        fail "Cannot read the UUID"

    configure_mounts "$U1" "$U2"

    mkdir -p "$STATE"

    if [ "$0" != "$SCRIPT" ]; then
        cp "$0" "$SCRIPT" ||
            fail "Failed to copy the installer"
    fi

    chmod 755 "$SCRIPT"

    echo "$U1" > "$STATE/extroot.uuid"
    echo "$U2" > "$STATE/data.uuid"

    write_resume_service
    install_fallback

    set_status extroot-varakozas

    mkdir -p /tmp/smarthome-copyroot

    mount --bind /overlay /tmp/smarthome-copyroot ||
        fail "Overlay bind failed"

    (
        set -o pipefail

        tar -C /tmp/smarthome-copyroot -cf - . |
            tar -C "$MNT" -xf -
    ) || fail "Overlay copy failed"

    umount /tmp/smarthome-copyroot ||
        fail "Bind umount failed"

    for f in \
        etc/config/fstab \
        etc/smarthome-installer/install.sh \
        etc/init.d/smarthome-installer; do

        [ -f "$MNT/upper/$f" ] ||
            fail "Not copied: $f"
    done

    sync

    umount "$DATA" ||
        fail "Data umount failed"

    umount "$MNT" ||
        fail "Extroot umount failed"

    msg "Extroot ready; rebooting"

    reboot
}

# ==================================================
# Extroot verification
# ==================================================

mounted_uuid() {
    exp=$1
    mp=$2

    dev=$(awk -v m="$mp" \
        '$2==m && $3=="ext4" {print $1;exit}' \
        /proc/mounts)

    [ -n "$dev" ] || return 1

    real=$(block info "$dev" 2>/dev/null |
        sed -n 's/.*UUID="\([^"]*\)".*/\1/p' |
        head -n 1)

    [ "$real" = "$exp" ]
}

check_extroot() {
    [ -s "$STATE/extroot.uuid" ] &&
    [ -s "$STATE/data.uuid" ] ||
        fail "Extroot state is missing"

    mounted_uuid "$(cat "$STATE/extroot.uuid")" /overlay ||
        fail "The expected extroot is not active"

    mounted_uuid "$(cat "$STATE/data.uuid")" /mnt ||
        fail "/mnt data partition is missing"
}

# ==================================================
# Backups
# ==================================================

backup_once() {
    mkdir -p "$STATE/backup"

    [ ! -f "$1" ] ||
    [ -f "$STATE/backup/$2" ] ||
        cp -p "$1" "$STATE/backup/$2"
}

# ==================================================
# English Domoticz database
# ==================================================

setup_database() {
    [ -f "$STATE/database-initialized" ] &&
        return 0

    /etc/init.d/domoticz stop 2>/dev/null || true

    mkdir -p \
        /lib/domoticz \
        "$DOMPLUG" \
        "$STATE/backup" \
        "$DOMWEB/templates"

    backup_once \
        /lib/domoticz/domoticz.db \
        domoticz.db.original

    fetch \
        "$FW/Database_EN/domoticz.db" \
        /lib/domoticz/domoticz.db

    rm -f \
        /lib/domoticz/domoticz.db-wal \
        /lib/domoticz/domoticz.db-shm

    touch "$STATE/database-initialized"
}

# ==================================================
# Python environment
# ==================================================

configure_python_path() {
    [ -f /etc/init.d/domoticz ] || return 1
    [ -x "$VENV/bin/python" ] || return 1

    # The embedded Python interpreter in Domoticz does not automatically
    # inherit the virtualenv just because the shell exported VIRTUAL_ENV.
    # Pass its site-packages directory directly through procd.
    site=$(
        "$VENV/bin/python" -c \
            'import sysconfig; print(sysconfig.get_paths()["purelib"])'
    ) || return 1

    [ -d "$site" ] || return 1

    # Keep upstream init logic intact. Remove only our former injections.
    sed -i \
        '/^# Szelessav Domoticz venv$/d; /^export VIRTUAL_ENV=\/opt\/smarthome\/domoticz-venv$/d; /^export PATH="\/opt\/smarthome\/domoticz-venv\/bin:\$PATH"$/d; /^[[:space:]]*# Szelessav Python environment (procd)$/d; /^[[:space:]]*procd_set_param env VIRTUAL_ENV=\/opt\/smarthome\/domoticz-venv$/d; /^[[:space:]]*procd_set_param env PATH=\/opt\/smarthome\/domoticz-venv\/bin:.*$/d; /^[[:space:]]*procd_set_param env PYTHONPATH=\/opt\/smarthome\/domoticz-venv\/lib\/python.*$/d; /^[[:space:]]*procd_set_param env "VIRTUAL_ENV=\/opt\/smarthome\/domoticz-venv".*$/d' \
        /etc/init.d/domoticz || return 1

    # One procd_set_param env call. Multiple calls would overwrite the key.
    sed -i \
        "/^[[:space:]]*procd_open_instance[[:space:]]*$/a\\
        # Szelessav Python environment (procd)\\
        procd_set_param env \"VIRTUAL_ENV=$VENV\" \"PYTHONPATH=$site\" \"PATH=$VENV/bin:/usr/sbin:/usr/bin:/sbin:/bin\"" \
        /etc/init.d/domoticz || return 1

    sh -n /etc/init.d/domoticz || return 1
    grep -Fq 'procd_set_param env "VIRTUAL_ENV=' /etc/init.d/domoticz || return 1
    msg "Domoticz procd PYTHONPATH: $site"
}

# ==================================================
# Domoticz and MQTT configuration
# ==================================================

configure_services() {
    msg "Szelessav firmware Domoticz/MQTT configuration"

    fetch \
        "$FW/config/domoticz" \
        /tmp/smarthome-domoticz-config

    fetch \
        "$FW/init.d/domoticz" \
        /tmp/smarthome-domoticz-init

    grep -q 'config ' /tmp/smarthome-domoticz-config ||
        fail "Invalid Domoticz UCI config"

    grep -q '^#!/' /tmp/smarthome-domoticz-init ||
        fail "Invalid Domoticz init script"

    /etc/init.d/domoticz stop 2>/dev/null || true

    backup_once \
        /etc/config/domoticz \
        domoticz.config.original

    backup_once \
        /etc/init.d/domoticz \
        domoticz.init.original

    cp /tmp/smarthome-domoticz-config \
        /etc/config/domoticz

    cp /tmp/smarthome-domoticz-init \
        /etc/init.d/domoticz

    chmod 755 /etc/init.d/domoticz

    rm -f /etc/init.d/domoticz.apk-new

    sed -i \
        's/user "domoticz"/user "root"/g;s|/var/lib|/lib|g' \
        /etc/init.d/domoticz

    sed -i \
        's|/var/lib|/lib|g' \
        /etc/config/domoticz

    uci set 'domoticz.@domoticz[0].userdata=/lib/domoticz/'
    uci commit domoticz

    # The Zigbee installation configures procd after creating the venv.

    mkdir -p /etc/mosquitto

    MOSQ=/etc/mosquitto/mosquitto.conf

    touch "$MOSQ"

    backup_once \
        "$MOSQ" \
        mosquitto.conf.original

    backup_once \
        /etc/config/mosquitto \
        mosquitto.uci.original

    sed -i \
        '/^[[:space:]]*allow_anonymous[[:space:]]*$/d' \
        "$MOSQ"

    grep -Eq \
        '^[[:space:]]*user[[:space:]]+root[[:space:]]*$' \
        "$MOSQ" ||
        echo 'user root' >> "$MOSQ"

    grep -Eq \
        '^[[:space:]]*allow_anonymous[[:space:]]+true[[:space:]]*$' \
        "$MOSQ" ||
        echo 'allow_anonymous true' >> "$MOSQ"

    uci -q get mosquitto.owrt >/dev/null 2>&1 ||
        uci set mosquitto.owrt=owrt

    uci -q get mosquitto.mosquitto >/dev/null 2>&1 ||
        uci set mosquitto.mosquitto=mosquitto

    uci set mosquitto.owrt.use_uci=1
    uci set mosquitto.mosquitto.log_dest=syslog
    uci set mosquitto.mosquitto.allow_anonymous=true
    uci set mosquitto.mosquitto.port=1883

    uci commit mosquitto
}

# ==================================================
# Git
# ==================================================

# Low-memory git: routers have little RAM; a full-history clone (e.g.
# Domoticz-Zigbee is ~144 MB) makes index-pack run out of memory
# ("fatal: fetch-pack: invalid index-pack output"). Use shallow clones.
GITLOW="-c pack.threads=1 -c pack.windowMemory=16m -c pack.deltaCacheSize=8m -c core.packedGitLimit=32m -c core.packedGitWindowSize=16m -c http.postBuffer=16m"

git_clone() {
    url=$1
    dir=$2
    branch=${3:-}

    if [ -d "$dir/.git" ]; then
        # shellcheck disable=SC2086
        git $GITLOW -C "$dir" pull --ff-only --depth 1 ||
            git $GITLOW -C "$dir" pull --ff-only ||
            fail "Git update failed: $dir"

        # shellcheck disable=SC2086
        git $GITLOW -C "$dir" \
            submodule update --init --recursive --depth 1 ||
            fail "Git submodule error: $dir"

    elif [ -e "$dir" ]; then
        fail "Not a Git repository: $dir"

    else
        mkdir -p "$(dirname "$dir")"

        try=0
        while :; do
            try=$((try+1))
            rm -rf "$dir"

            # shellcheck disable=SC2086
            if [ -n "$branch" ]; then
                git $GITLOW clone --depth 1 --single-branch \
                    -b "$branch" \
                    --recurse-submodules --shallow-submodules \
                    "$url" "$dir" && break
            else
                git $GITLOW clone --depth 1 --single-branch \
                    "$url" "$dir" && break
            fi

            rm -rf "$dir"
            [ "$try" -lt 3 ] ||
                fail "Git clone failed: $url"
            warn "Git clone retry ($try/3): $url"
            sleep 5
        done
    fi
}

# ==================================================
# Domoticz plugins
# ==================================================

plugin() {
    repo=$1
    name=$2
    dir="$DOMPLUG/$name"

    git_clone "$GIT/$repo.git" "$dir"

    [ -f "$dir/plugin.py" ] ||
        fail "plugin.py missing: $repo"

    if [ -d "$dir/viewer" ]; then
        mkdir -p "$DOMWEB/templates"

        find "$dir/viewer" \
            -maxdepth 1 \
            -type f \
            \( -name '*.js' -o -name '*.json' -o -name '*.html' \) \
            -exec cp -f '{}' "$DOMWEB/templates/" \;
    fi
}

install_plugins() {
    plugin Domoticz-DSVT DSVT_HMV_ZONE_12
    plugin Domoticz-ASC-Shutter-Controller ASC_Shutter_Redony
    plugin Domoticz-Automatic-Watering-System Automatic_watering
    plugin Domoticz-JEK-Presence-Switch JelenletKapcsolo
    plugin Domoticz-Solar-Collector NKV_Napkollektor_Vezerlo
    plugin domoticz-ir-climate-controller IR_climate_controller
    plugin ADA_P1_meter_for_Domoticz ADA_P1_meter
    plugin HomeWizard-Wifi-p1-plugin-Extended HomeWizard-Wifi-p1-plugin-Extended
    plugin EV_Charge_Control EV_Charge_Control
    plugin Domoticz-Solplanet Domoticz-Solplanet
    plugin Domoticz-Fronius-Extended Domoticz-Fronius-Extended
    plugin Domoticz-Huawei-Inverter-Extended Domoticz-Huawei-Inverter-Extended
}

# ==================================================
# Huawei inverter Python dependencies
# ==================================================

install_huawei_dependencies() {
    msg "Huawei inverter: installing Python dependencies"

    req="$DOMPLUG/Domoticz-Huawei-Inverter-Extended/requirements.txt"
    [ -s "$req" ] || return 1

    # Huawei must work even when optional Zigbee was not selected.
    if [ ! -x "$VENV/bin/python" ]; then
        pkg_add python3-venv || return 1
        mkdir -p "$(dirname "$VENV")" || return 1
        python3 -m venv --system-site-packages "$VENV" || return 1
    fi

    [ -f "$VENV/pyvenv.cfg" ] || return 1
    sed -i \
        's/^include-system-site-packages = .*/include-system-site-packages = true/' \
        "$VENV/pyvenv.cfg" || return 1

    # Use the same interpreter environment as Domoticz; not the system pip.
    "$VENV/bin/python" -m pip install \
        --disable-pip-version-check \
        --prefer-binary \
        --only-binary=:all: \
        -r "$req" || return 1

    "$VENV/bin/python" -c \
        'from huawei_solar import AsyncHuaweiSolar; import pymodbus; print("Huawei Python imports: OK")' || return 1

    configure_python_path || return 1
    return 0
}

# ==================================================
# Szelessav themes
# ==================================================

install_themes() {
    git_clone \
        "$GIT/OpenWrt-Szelessav-Theme.git" \
        /opt/smarthome/OpenWrt-Szelessav-Theme

    (
        cd /opt/smarthome/OpenWrt-Szelessav-Theme
        sh install.sh
    ) || fail "LuCI theme installation failed"

    git_clone \
        "$GIT/Domoticz-Szelessav-Themes.git" \
        /opt/smarthome/Domoticz-Szelessav-Themes

    for theme in szelessav_dark szelessav_light; do
        src=/opt/smarthome/Domoticz-Szelessav-Themes/$theme

        [ -d "$src" ] ||
            fail "Theme missing: $theme"

        mkdir -p "$DOMWEB/styles/$theme"

        cp -R "$src/." "$DOMWEB/styles/$theme/" ||
            fail "Failed to copy theme files: $theme"

        for asset in custom.css custom.js favicon.ico theme.json; do
            [ -s "$DOMWEB/styles/$theme/$asset" ] ||
                fail "Theme file missing: $theme/$asset"
        done
    done

    # Default Domoticz browser favicon uses /favicon.ico, not the theme path.
    cp -f "$DOMWEB/styles/szelessav_light/favicon.ico" "$DOMWEB/favicon.ico" ||
        fail "Failed to copy the Szelessav favicon"
}

# ==================================================
# Presence
# ==================================================

install_presence() {
    fetch \
        "$RAW/openwrt-presence/main/install.sh" \
        /tmp/smarthome-presence.sh

    sh /tmp/smarthome-presence.sh ||
        fail "Presence installation failed"
}

# ==================================================
# MemoryLogging
# ==================================================

install_memory() {
    mkdir -p /lib/domoticz /etc/crontabs

    fetch \
        "$FW/MemoryLogging.sh" \
        /lib/domoticz/MemoryLogging.sh

    chmod 755 /lib/domoticz/MemoryLogging.sh

    fetch \
        "$FW/crontabs/root" \
        /tmp/smarthome-crontab

    touch /etc/crontabs/root

    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            ''|'#'*) continue ;;
        esac

        grep -Fqx -- "$line" /etc/crontabs/root ||
            echo "$line" >> /etc/crontabs/root

    done < /tmp/smarthome-crontab

    /etc/init.d/cron restart
}

# ==================================================
# Zigbee choice
# ==================================================

zigbee_wanted() {
    [ "$(cat "$ZIGBEE_FILE" 2>/dev/null || echo yes)" != no ]
}

# Sets ZB_RAM, ZB_CPU, ZB_ARCH, ZB_USB, ZB_REC (yes/limited/no), ZB_WHY.
zigbee_assess() {
    ZB_RAM=$(awk '/^MemTotal:/ {printf "%d", $2/1024; exit}' \
        /proc/meminfo 2>/dev/null || true)
    ZB_RAM=${ZB_RAM:-0}

    ZB_CPU=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null || true)
    case "$ZB_CPU" in
        ''|*[!0-9]*|0) ZB_CPU=1 ;;
    esac

    ZB_ARCH=$(uname -m 2>/dev/null || echo unknown)

    # Common USB serial chips of Zigbee coordinators: Silicon Labs CP210x,
    # WCH CH34x, FTDI, Texas Instruments, dresden elektronik (ConBee).
    ZB_USB=no
    for v in /sys/bus/usb/devices/*/idVendor; do
        [ -r "$v" ] || continue
        case "$(cat "$v" 2>/dev/null)" in
            10c4|1a86|0403|0451|1cf1)
                ZB_USB=yes
                ;;
        esac
    done

    ZB_REC=yes
    ZB_WHY=

    if [ "$ZB_RAM" -lt "$ZB_RAM_MIN" ]; then
        ZB_REC=no
        ZB_WHY='less than 256 MB of RAM'
    elif [ "$ZB_CPU" -lt "$ZB_CPU_MIN" ]; then
        ZB_REC=no
        ZB_WHY='single-core CPU'
    elif [ "$ZB_RAM" -lt "$ZB_RAM_GOOD" ]; then
        ZB_REC=limited
        ZB_WHY='less than 512 MB of RAM'
    else
        case "$ZB_ARCH" in
            mips*)
                ZB_REC=limited
                ZB_WHY='MIPS CPU: the Python-based Zigbee stack runs slowly on it'
                ;;
        esac
    fi
}

zigbee_report() {
    msg "Zigbee: hardware assessment"

    printf '  Memory (RAM):    %s MB\n' "$ZB_RAM"
    printf '  CPU cores:       %s (%s)\n' "$ZB_CPU" "$ZB_ARCH"

    if [ "$ZB_USB" = yes ]; then
        printf '%s\n' '  USB serial adapter (possible Zigbee coordinator): detected'
    else
        printf '%s\n' '  USB serial adapter (possible Zigbee coordinator): not detected (it can be connected later)'
    fi

    case "$ZB_REC" in
        yes)
            msg "RECOMMENDED: Zigbee runs comfortably on this device."
            ;;
        limited)
            msg "POSSIBLE, BUT NOT RECOMMENDED: Zigbee can be installed, but the whole system may become slow. Choose it only if you really need it, with a few Zigbee devices."
            ;;
        *)
            msg "NOT RECOMMENDED: Zigbee would make the whole system too slow on this device."
            ;;
    esac

    if [ -n "$ZB_WHY" ]; then
        printf 'Reason: %s\n' "$ZB_WHY"
    fi
}

zigbee_choose() {
    zigbee_assess
    zigbee_report

    if [ "$ZB_REC" = yes ]; then
        default=yes
        hint='y'
    else
        default=no
        hint='n'
    fi

    if [ -n "$ZIGBEE_ARG" ]; then
        choice=$ZIGBEE_ARG

        if [ "$choice" = yes ]; then
            msg "$(printf 'Zigbee choice from the command line: %s' 'install')"
        else
            msg "$(printf 'Zigbee choice from the command line: %s' 'skip')"
        fi
    else
        while :; do
            printf '\n'
            printf 'Install Zigbee support? (y/n) [default: %s]: ' "$hint"

            if ! IFS= read -r answer; then
                printf '\n'
                msg "No answer; following the recommendation."
                choice=$default
                break
            fi

            case "$answer" in
                '')
                    choice=$default
                    break
                    ;;
                y|Y|yes|YES|Yes)
                    choice=yes
                    break
                    ;;
                n|N|no|NO|No)
                    choice=no
                    break
                    ;;
                *)
                    printf '%s\n' 'Please answer y or n.'
                    ;;
            esac
        done
    fi

    if [ "$choice" = yes ] && [ "$ZB_REC" = no ]; then
        warn "Zigbee is NOT recommended on this device, but it will be installed as requested."
    fi

    mkdir -p "$STATE"
    echo "$choice" > "$ZIGBEE_FILE"
    sync

    if [ "$choice" = yes ]; then
        msg "Zigbee: will be installed"
    else
        msg "Zigbee: skipped. It can be added later with: sh /etc/smarthome-installer/install.sh --add-zigbee"
    fi
}

zigbee_status() {
    if ! zigbee_wanted; then
        echo 'not requested (skipped)'
    elif done_step zigbee; then
        echo 'installed'
    elif [ -f "$STATE/zigbee-error" ]; then
        echo 'installation error'
    else
        echo 'requested, not installed yet'
    fi
}

# Add Zigbee to a finished installation (or retry after a Zigbee error).
add_zigbee() {
    case "$(status)" in
        kesz|kesz-zigbee-hibaval)
            ;;
        *)
            fail "$(printf 'Zigbee can only be added to a finished installation. Current status: %s' "$(status)")"
            ;;
    esac

    check_os
    check_extroot

    if zigbee_wanted && done_step zigbee; then
        msg "Zigbee is already installed"
        return 0
    fi

    zigbee_assess
    zigbee_report

    if [ "$ZB_REC" = no ]; then
        warn "Zigbee is NOT recommended on this device, but it will be installed as requested."
    fi

    msg "Adding Zigbee. This can take a long time; keep this window open until it finishes."

    echo yes > "$ZIGBEE_FILE"
    set_status kesz-zigbee-hibaval

    pkg_update
    zigbee_safe
    check_domoticz

    set_status kesz
    msg "Zigbee added successfully"
}

# ==================================================
# Zigbee stable9
# ==================================================

zigbee_install() {
    msg "Zigbee stable9: full Python dependency installation and verification"

    # Native packages on OpenWrt must come from apk, not a local pip build.
    pkg_add \
        python3 python3-pip python3-cffi python3-cryptography \
        git-http kmod-usb-serial || return 1

    python3 -m venv --help >/dev/null 2>&1 || pkg_try python3-venv
    python3 -m venv --help >/dev/null 2>&1 || return 1

    # Optional chipset drivers and native dependencies.
    for p in \
        kmod-usb-serial-cp210x kmod-usb-serial-ch341 \
        kmod-usb-serial-ftdi python3-aiohttp python3-attrs \
        python3-jsonschema python3-cryptodome python3-voluptuous \
        python3-typing-extensions python3-urllib3 python3-certifi \
        python3-distro python3-packaging; do
        pkg_try "$p"
    done

    # Restore our local constraints.txt edit so 'git pull --ff-only' works.
    if [ -d "$DOMPLUG/Domoticz-Zigbee/.git" ]; then
        git -C "$DOMPLUG/Domoticz-Zigbee" checkout -- constraints.txt 2>/dev/null || true
    fi

    git_clone \
        https://github.com/zigbeefordomoticz/Domoticz-Zigbee.git \
        "$DOMPLUG/Domoticz-Zigbee" stable9

    [ -s "$DOMPLUG/Domoticz-Zigbee/requirements.txt" ] || return 1
    [ -s "$DOMPLUG/Domoticz-Zigbee/constraints.txt" ] || return 1

    # stable9 caps cryptography (<=40.0.2) for Raspberry Pi wheel reasons
    # only; zigpy has no upper bound. The plugin re-checks constraints.txt at
    # every start (pluginHelpers.check_requirements) and refuses to run, so
    # the cap on the OpenWrt-native apk modules must be lifted in the file.
    sed -i -E \
        's/^[[:space:]]*(cryptography|cffi)[[:space:]]*[<>=!~].*$/\1/' \
        "$DOMPLUG/Domoticz-Zigbee/constraints.txt" || return 1
    if grep -Eq '^[[:space:]]*(cryptography|cffi)[[:space:]]*[<>=!~]' \
        "$DOMPLUG/Domoticz-Zigbee/constraints.txt"; then
        return 1
    fi

    if [ ! -x "$VENV/bin/python" ]; then
        python3 -m venv --system-site-packages "$VENV" || return 1
    fi
    sed -i \
        's/^include-system-site-packages = .*/include-system-site-packages = true/' \
        "$VENV/pyvenv.cfg" || return 1

    # Fail early if the system's native libraries are not importable.
    "$VENV/bin/python" -c 'import cryptography,cffi' || return 1

    # Native compiled OpenWrt modules are kept from apk. All OTHER pinned
    # stable9 constraints (including charset-normalizer and jsonschema) are
    # installed into the venv even if a different system version exists.
    # Constraints alone do not install packages: add them to requirements.
    "$VENV/bin/python" - \
        "$DOMPLUG/Domoticz-Zigbee/requirements.txt" \
        "$DOMPLUG/Domoticz-Zigbee/constraints.txt" \
        "$STATE" <<'PYREQ' || return 1
import re
import sys
import importlib.metadata as meta
from pathlib import Path
from pip._vendor.packaging.requirements import Requirement
from pip._vendor.packaging.utils import canonicalize_name

req, con, out = map(Path, sys.argv[1:])
native = {'cryptography', 'cffi'}

def lines(path):
    for raw in path.read_text().splitlines():
        value = raw.strip()
        if not value or value.startswith('#'):
            continue
        # The constraints file is handled separately.
        if value in ('-c constraints.txt', '-c=constraints.txt'):
            continue

        # Any additional pip directive needs explicit handling, not silence.
        if value.startswith('-'):
            raise RuntimeError('Unsupported Zigbee requirement directive: ' + value)

        yield value

requirements = list(lines(req))
constraints = list(lines(con))
selected = []
seen = set()

for value in constraints + requirements:
    parsed = Requirement(value)
    name = canonicalize_name(parsed.name)
    if name in native:
        if name not in seen:
            actual = meta.version(name)
            if parsed.specifier and not parsed.specifier.contains(actual, prereleases=True):
                # Upstream stable9 caps cryptography (<=40.0.2) only to avoid
                # Rust builds on Raspberry Pi; zigpy itself needs no upper
                # bound. OpenWrt must use the apk-provided native build.
                print('[WARNING] OpenWrt native {}={} is outside the stable9 {} '
                      'constraint; keeping the native apk version'
                      .format(name, actual, parsed.specifier), file=sys.stderr)
            seen.add(name)
        continue
    if value not in selected:
        selected.append(value)

# Keep the native OpenWrt versions pinned for pip dependency resolution.
for name in sorted(native):
    constraints.append('{}=={}'.format(name, meta.version(name)))

(out / 'zigbee-req-v25.txt').write_text('\n'.join(selected) + '\n')
(out / 'zigbee-con-v25.txt').write_text('\n'.join(
    x for x in constraints if canonicalize_name(Requirement(x).name) not in native
) + '\n' + '\n'.join('{}=={}'.format(x, meta.version(x)) for x in sorted(native)) + '\n')
print('Zigbee: {} required packages/constraints'.format(len(selected)))
PYREQ

    # Never attempt compiling native extensions on OpenWrt. If the required
    # compatible binary wheel is unavailable, stop with an explicit error.
    "$VENV/bin/python" -m pip install \
        --disable-pip-version-check \
        --upgrade \
        --prefer-binary \
        --only-binary=:all: \
        -c "$STATE/zigbee-con-v25.txt" \
        -r "$STATE/zigbee-req-v25.txt" || return 1

    # stable9 imports distro directly; install if not already included.
    "$VENV/bin/python" -m pip install \
        --disable-pip-version-check --no-deps distro || return 1

    # Every explicit version in upstream constraints must be satisfied.
    "$VENV/bin/python" - \
        "$DOMPLUG/Domoticz-Zigbee/constraints.txt" <<'PYVERIFY' || return 1
import sys
import importlib.metadata as meta
from pip._vendor.packaging.requirements import Requirement
for raw in open(sys.argv[1], encoding='utf-8'):
    line = raw.strip()
    if not line or line.startswith('#'):
        continue
    requirement = Requirement(line)
    if requirement.name.lower() in ('cryptography', 'cffi'):
        # Native apk modules: checked by pip check and the import test.
        print('Zigbee constraint SKIP (OpenWrt native): {} {}'
              .format(requirement.name, meta.version(requirement.name)))
        continue
    actual = meta.version(requirement.name)
    if requirement.specifier and not requirement.specifier.contains(actual, prereleases=True):
        raise SystemExit('Zigbee constraint mismatch: {} installed={} required={}'
                         .format(requirement.name, actual, requirement.specifier))
    print('Zigbee constraint OK: {} {}'.format(requirement.name, actual))
PYVERIFY

    # Hard validation: do not mark Zigbee installed on partial success.
    "$VENV/bin/python" -m pip check || return 1
    "$VENV/bin/python" - <<'PYTEST' || return 1
import importlib
modules = (
    'cryptography', 'cffi', 'jsonschema', 'zigpy',
    'z4d_certified_devices', 'distro',
    'zigpy_znp', 'zigpy_deconz',
)
for module in modules:
    importlib.import_module(module)
print('Zigbee core Python imports: OK')
PYTEST

    # shellcheck disable=SC2086
    git $GITLOW -C "$DOMPLUG/Domoticz-Zigbee" \
        submodule update --init --recursive --depth 1 || return 1

    configure_python_path || return 1
    chmod 755 "$DOMPLUG/Domoticz-Zigbee/plugin.py" || return 1
    return 0
}

zigbee_safe() {
    if ! zigbee_wanted; then
        rm -f "$STATE/zigbee-error"
        msg "Zigbee: skipped (not requested during installation)"
        return 0
    fi

    done_step zigbee && return 0

    if zigbee_install; then
        mark zigbee
        rm -f "$STATE/zigbee-error"
        msg "Zigbee dependencies OK"
    else
        touch "$STATE/zigbee-error"
        fail "Zigbee dependencies are incomplete; the installation cannot be marked successful. See the pip/import error above."
    fi
}

# ==================================================
# Domoticz and MQTT verification
# ==================================================

check_domoticz() {
    /etc/init.d/domoticz enable ||
        fail "Failed to enable Domoticz autostart"

    /etc/init.d/mosquitto enable ||
        fail "Failed to enable MQTT autostart"

    /etc/init.d/mosquitto restart ||
        fail "MQTT failed to start"

    /etc/init.d/domoticz restart ||
        fail "Domoticz failed to start"

    n=0

    while [ "$n" -lt 18 ]; do
        if curl -fsS --max-time 4 \
            http://127.0.0.1:8080/ >/dev/null 2>&1; then

            msg "Domoticz HTTP: working"
            return 0
        fi

        n=$((n+1))
        sleep 5
    done

    fail "Domoticz does not respond on port 8080. Check: logread | grep -i domoticz"
}

# ==================================================
# Network+
# ==================================================

networkplus_ok() {
    [ -s /etc/networkplus-install/manifest ] &&
    [ -x /etc/init.d/networkplus ] &&
    [ -x /usr/libexec/rpcd/networkplus ]
}

install_ipdns() {
    msg "Installing ipdns.hu DDNS provider"

    mkdir -p /usr/share/ddns/default || return 1

    cat > /usr/share/ddns/default/ipdns.hu.json <<'EOS' || return 1
{
        "name": "ipdns.hu",
        "ipv4": {
                "url": "http://[USERNAME]:[PASSWORD]@update.ipdns.hu/update?hostname=[DOMAIN]&myip=[IP]",
                "answer": "good|nochg"
        }
}
EOS

    chmod 644 /usr/share/ddns/default/ipdns.hu.json || return 1
}
finish() {
    networkplus_ok ||
        fail "Network+ is not installed"

    step ipdns install_ipdns

    if [ ! -f "$STATE/zigbee-error" ]; then
        set_status kesz
    else
        set_status kesz-zigbee-hibaval
    fi

    "$INIT" disable 2>/dev/null || true

    msg "Installation finished: $(status)"
}

install_networkplus() {
    if networkplus_ok; then
        finish
        return 0
    fi

    fetch \
        "$RAW/openwrt-networkplus/main/install.sh" \
        /tmp/smarthome-networkplus.sh

    sh /tmp/smarthome-networkplus.sh ||
        fail "Network+ installation failed"

    finish
}

# ==================================================
# Attended Sysupgrade login check
# ==================================================

disable_upgrade_check() {
    [ -f /etc/config/attendedsysupgrade ] || return 0

    current=$(uci -q get attendedsysupgrade.client.login_check_for_upgrades 2>/dev/null || true)
    [ -z "$current" ] || return 0

    # Respect existing user settings; only initialize an absent option.
    uci -q get attendedsysupgrade.client >/dev/null 2>&1 || return 0
    uci set attendedsysupgrade.client.login_check_for_upgrades='0' || return 1
    uci commit attendedsysupgrade || return 1
    msg "Attended Sysupgrade login upgrade check: disabled"
}

# ==================================================
# Complete SmartHome installation
# ==================================================

install_stack() {
    check_os
    check_extroot

    ver_ge "$VER" 25.12.0 ||
        fail "OpenWrt 25.12.0 is required"

    [ "$PKG" = apk ] ||
        fail "apk is required"

    set_status telepites-folyamatban

    if ! done_step packages; then
        pkg_update

        pkg_add \
            curl \
            git-http \
            ca-bundle \
            unzip \
            luci \
            domoticz \
            mosquitto-nossl \
            luci-app-mosquitto \
            python3 \
            python3-pip \
            nano ||
            fail "Base package installation failed"

        pkg_add \
            mc \
            adblock-fast \
            luci-app-adblock-fast \
            banip \
            luci-app-banip || {

            warn "Optional package group not fully installed; trying one by one"

            for p in \
                mc \
                adblock-fast \
                luci-app-adblock-fast \
                banip \
                luci-app-banip; do

                pkg_try "$p"
            done
        }

        mark packages
    fi

    mkdir -p /opt/smarthome "$DOMPLUG"

    step database setup_database
    step fwconfig configure_services
    step themes install_themes
    step presence install_presence
    step plugins install_plugins
    step memory install_memory
    step huawei-deps install_huawei_dependencies

    zigbee_safe

    uci set luci.main.lang=en
    uci commit luci

    disable_upgrade_check

    check_domoticz

    set_status networkplus-varakozas

    install_networkplus
}

# ==================================================
# Automatic continuation
# ==================================================

resume() {
    case "$(status)" in
        firmware-varakozas)
            check_os
            require_internal

            [ -f "$STATE/target-version" ] ||
                fail "Missing target firmware version"

            goal=$(cat "$STATE/target-version")

            ver_ge "$VER" "$goal" ||
                fail "The firmware upgrade did not happen: $VER (target: $goal)"

            [ "$PKG" = apk ] ||
                fail "apk is not running after the upgrade"

            prepare_extroot
            ;;

        extroot-varakozas|telepites-folyamatban)
            install_stack
            ;;

        networkplus-varakozas)
            check_os
            check_extroot
            check_domoticz
            install_networkplus
            ;;

        kesz|kesz-zigbee-hibaval)
            msg "Installer has already finished: $(status)"
            ;;

        *)
            fail "Unknown resume state: $(status)"
            ;;
    esac
}

# ==================================================
# Main
# ==================================================

ACTION=

for arg in "$@"; do
    case "$arg" in
        --install|--resume|--status|--add-zigbee)
            [ -z "$ACTION" ] ||
                fail "Usage: sh $0 [--install [--zigbee|--no-zigbee] | --resume | --status | --add-zigbee]"
            ACTION=$arg
            ;;
        --zigbee)
            ZIGBEE_ARG=yes
            ;;
        --no-zigbee)
            ZIGBEE_ARG=no
            ;;
        *)
            fail "Usage: sh $0 [--install [--zigbee|--no-zigbee] | --resume | --status | --add-zigbee]"
            ;;
    esac
done

ACTION=${ACTION:---install}

# --zigbee / --no-zigbee only make sense for a new installation.
if [ -n "$ZIGBEE_ARG" ] && [ "$ACTION" != --install ]; then
    fail "Usage: sh $0 [--install [--zigbee|--no-zigbee] | --resume | --status | --add-zigbee]"
fi

case "$ACTION" in
    --install)
        acquire_lock
        version_gate
        prepare_extroot
        ;;

    --resume)
        acquire_lock
        resume
        ;;

    --status)
        echo "Status: $(status)"
        echo "Zigbee: $(zigbee_status)"

        if [ -f "$LOG" ]; then
            tail -n 30 "$LOG"
        fi
        ;;

    --add-zigbee)
        acquire_lock
        add_zigbee
        ;;
esac
