#!/bin/sh
set -eu
analytics_config_enabled() (
    # A failed lookup only proves absence if its existing parent can be searched.
    parent=$1
    while [ ! -e "$parent" ] && [ ! -L "$parent" ]; do
        parent=$(dirname "$parent") || exit 1
    done
    [ -d "$parent" ] && [ -x "$parent" ] || exit 1
    config=$1/config.toml
    [ -e "$config" ] || [ -L "$config" ] || exit 0
    [ -f "$config" ] && [ -r "$config" ] || exit 1

    reader=$dest/karma
    if [ ! -f "$reader" ] || [ ! -x "$reader" ]; then
        reader=$(command -v karma) || exit 1
    fi
    # The CLI can migrate its home on startup. Give the settings reader only a private copy.
    umask 077
    settings_home=$(mktemp -d) || exit 1
    trap 'rm -rf "$settings_home"' EXIT
    cat "$config" > "$settings_home/config.toml" || exit 1
    enabled=$(KARMA_HOME="$settings_home" KARMA_SUPERVISOR_CTL=/bin/false "$reader" --json settings get telemetry) || exit 1
    [ "$enabled" = true ]
)
analytics_hash_device() {
    # Match karmayoga_analytics: normalize a UUID, then hash its app-scoped representation.
    uuid=$(printf '%s\n' "$1" | awk '
        { raw = raw (NR == 1 ? "" : "\n") $0 }
        END {
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", raw)
            if (raw ~ /^urn:uuid:/) {
                if (length(raw) != 45) exit 1
                raw = substr(raw, 10)
            } else if (raw ~ /^\{.*\}$/) {
                if (length(raw) != 38) exit 1
                raw = substr(raw, 2, 36)
            }
            if (length(raw) == 36 && substr(raw, 9, 1) == "-" && substr(raw, 14, 1) == "-" &&
                substr(raw, 19, 1) == "-" && substr(raw, 24, 1) == "-") gsub(/-/, "", raw)
            if (length(raw) != 32 || raw ~ /[^0-9a-fA-F]/) exit 1
            raw = toupper(raw)
            printf "%s-%s-%s-%s-%s", substr(raw, 1, 8), substr(raw, 9, 4), substr(raw, 13, 4), substr(raw, 17, 4), substr(raw, 21)
        }') || return 1
    if command -v sha256sum >/dev/null 2>&1; then
        set -- sha256sum
    elif command -v shasum >/dev/null 2>&1; then
        set -- shasum -a 256
    else
        return 1
    fi
    hashed=$(printf 'com.karmayoga.api/device/v1\ncom.karmayoga.karma\n%s' "$uuid" | "$@") || return 1
    printf '%s' "${hashed%% *}"
}
analytics_valid_device() {
    [ "${#1}" = 64 ] || return 1
    case "$1" in *[!0-9a-f]*) return 1 ;; esac
}
analytics_saved_device() {
    [ -f "$1" ] || return 1
    size=$(wc -c < "$1") || return 1
    [ "$size" -eq 64 ] || return 1
    saved=$(cat "$1") || return 1
    analytics_valid_device "$saved" || return 1
    printf '%s' "$saved"
}
analytics_store_device() (
    umask 077
    [ ! -L "$1" ] && mkdir -p "$1" || exit 1
    chmod 700 "$1" || :
    file=$1/device
    lock_tool=
    if command -v flock >/dev/null 2>&1; then
        lock_tool=flock
    elif command -v perl >/dev/null 2>&1; then
        lock_tool=perl
    fi
    if [ -n "$lock_tool" ]; then
        lock=$1/.device-write.lock
        [ ! -L "$lock" ] || exit 1
        # Keep the inode in place so waiting and future writers share the same kernel lock.
        exec 9<>"$lock"
        case "$lock_tool" in
            flock) flock -w 1 9 || exit 1 ;;
            perl) perl -e 'alarm 1; flock STDIN, 2 or exit 1' <&9 || exit 1 ;;
        esac
    fi
    staged=
    trap '[ -z "$staged" ] || rm -f "$staged"' EXIT
    saved=$(analytics_saved_device "$file") || saved=
    if [ -n "$saved" ] && { [ -z "$2" ] || [ "$saved" = "$2" ]; }; then
        [ -L "$file" ] || chmod 600 "$file" || :
        printf '%s' "$saved"
        exit 0
    fi

    id=$2
    if [ -z "$id" ]; then
        if [ -r /proc/sys/kernel/random/uuid ]; then
            random_uuid=$(cat /proc/sys/kernel/random/uuid) || random_uuid=
        else
            random_uuid=$(uuidgen) || random_uuid=
        fi
        id=$(analytics_hash_device "$random_uuid") || id=
        if ! analytics_valid_device "$id"; then
            id=$(od -An -v -N 32 -tx1 /dev/urandom | tr -d '[:space:]')
        fi
    fi
    analytics_valid_device "$id" && [ ! -d "$file" ] || exit 1
    staged=$(mktemp "$1/.device.XXXXXX") || exit 1
    printf '%s' "$id" > "$staged" || exit 1
    if [ -z "$2" ] && [ ! -e "$file" ] && [ ! -L "$file" ]; then
        # Older Karma binaries may still rename their own fallback over ours during first use.
        ln "$staged" "$file" || :
    elif [ -n "$2" ] || { [ -n "$lock_tool" ] && ! analytics_saved_device "$file" >/dev/null; }; then
        mv -f "$staged" "$file" || exit 1
        staged=
    fi
    analytics_saved_device "$file"
)
analytics_device() {
    case "$1" in
        Darwin)
            raw=$(/usr/sbin/ioreg -rd1 -c IOPlatformExpertDevice |
                sed -n 's/.*"IOPlatformUUID" = "\([^"]*\)".*/\1/p' | head -n 1) ;;
        Linux) raw=$(cat /etc/machine-id) || raw= ;;
        *) raw= ;;
    esac
    if id=$(analytics_hash_device "$raw") && analytics_valid_device "$id"; then
        analytics_store_device "$2" "$id" >/dev/null || :
        printf '%s' "$id"
    else
        analytics_store_device "$2" ''
    fi
}
analytics() {
    [ "${DO_NOT_TRACK:-}" != 1 ] && [ -z "${KARMA_SESSION_ID:-}$suffix" ] &&
        [ -z "${KARMA_SUPERVISOR_CTL+x}" ] || return 0
    (
        export LC_ALL=C
        trap '' HUP
        # Custom release sources are commonly test fixtures. Tests can only send to loopback.
        set -- "$1" "$2" "${KARMA_INSTALL_ANALYTICS_PORT:-}"
        endpoint=https://analytics-api.karmayogasoftware.com/v1/step
        if [ -n "$3" ]; then
            case "$3" in *[!0-9]*) exit 0 ;; esac
            endpoint=http://127.0.0.1:$3/v1/step
        elif [ -n "${KARMA_RELEASE_URL:-}" ]; then
            exit 0
        fi
        root=${KARMA_HOME-"$HOME/.karmayoga/karma"}
        root=${root:-.}
        case "$root" in /*) ;; *) root=./$root ;; esac
        analytics_config_enabled "$root" || exit 0
        system=$(uname -s) || system=
        case "$system" in Darwin) family=macOS ;; Linux) family=Linux ;; *) family=Other ;; esac
        case "$(uname -m)" in
            x86_64|amd64) machine=x86_64 ;;
            aarch64|arm64) machine=arm64 ;;
            *) machine=other ;;
        esac
        id=$(analytics_device "$system" "$root/analytics") || exit 0
        release=${version:-unknown}
        case "$release" in [!a-zA-Z0-9]*|*[!a-zA-Z0-9.-]*) release=unknown ;; esac
        [ "${#release}" -le 64 ] || release=unknown
        data=$(printf '{"app":"com.karmayoga.karma","device":"%s","app_version":"%s","os_version":"%s %s","step":"install","outcome":"%s","detail":"%s"}' \
            "$id" "$release" "$family" "$machine" "$1" "$2")
        if [ -n "$3" ]; then
            set -- --noproxy '*'
        else
            set --
        fi
        curl -q -fsS --max-time 2 "$@" -H 'Content-Type: application/json' --data "$data" "$endpoint" || :
    ) </dev/null >/dev/null 2>&1 &
}
fail() {
    analytics install_failed "$2"
    [ -n "$n" ] || { printf '%s✗%s %s\n' "$red" "$reset" "$1" >&2; exit 1; }
    stop; show "${red}✗${reset}" "$1"; exit 1
}
# Finder launches without the installer's environment; leave the actual location for the app.
record_binary() {
    receipt_dir=$HOME/.karmayoga/karma
    receipt=
    if ! { mkdir -p "$receipt_dir" && receipt=$(mktemp "$receipt_dir/.installed-binary.XXXXXX") &&
        printf '%s\n' "$1" > "$receipt" && mv -f "$receipt" "$receipt_dir/installed-binary"; }; then
        [ -z "$receipt" ] || rm -f "$receipt" || :
        printf '%s\n' 'Warning: the Karma Yoga CLI location could not be recorded. The app will try its standard binary paths.' >&2
    fi
}
usage='Usage: curl -fsSL https://karmayogaapp.com/install.sh | sh -s -- [--dev]'
releases=https://get.karmayogaapp.com
suffix=
init='karma init'
for arg in "$@"; do
    case "$arg" in
        --dev) releases=https://dev.karmayogaapp.com; suffix=-debug ;;
        -h|--help) echo "$usage"; exit 0 ;;
        *) echo "$usage" >&2; exit 1 ;;
    esac
done
# A session install updates its running CLI through the server, which owns the restart and log.
# Record the launch path before exec: a server restart can end this shell.
# Even if update refuses or fails, the receipt names the CLI this shell runs.
# Keep the CLI's role check, including its refusal for crew agents.
if [ -n "${KARMA_SESSION_ID:-}" ] && [ -n "${KMUX:-}" ] && [ -n "${TMUX_PANE:-}" ]; then
    cli=$(command -v karma) || cli=
    [ -x "$cli" ] || cli=${KARMA_INSTALL_DIR:-$HOME/.local/bin}/karma
    if [ -f "$cli" ] && [ -x "$cli" ] && "$cli" crew status --json >/dev/null 2>&1; then
        record_binary "$(CDPATH= cd -- "$(dirname "$cli")" && pwd)/karma"
        exec "$cli" update "$@" --yes
    fi
fi
# On a terminal each step pulses in place until it is done; elsewhere it is one plain line once done.
tty='' clear='' green='' red='' bold='' dim='' orange='' reset=''
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    tty=1 clear=$(printf '\r\033[J') green=$(printf '\033[32m') red=$(printf '\033[31m') bold=$(printf '\033[1m')
    dim=$(printf '\033[2m') orange=$(printf '\033[38;2;255;154;82m') reset=$(printf '\033[0m')
fi
# Step $n's line with the mark $1 and, after it, the detail $2.
show() {
    printf '%s%s %s/%s  %s%s\n' "$clear" "$1" "$n" "$total" "$title" "${2:+  $dim$2$reset}"
}
# Pulses step $n with $live's detail until $work/stop exists. Once a line matching $boundary shows
# in karma's errors, step $n is done with $detail and step $n+1, $after, pulses on.
pulse() {
    i=0
    while [ -d "$work" ] && [ ! -e "$work/stop" ]; do
        if [ -n "$boundary" ] && grep -qx "$boundary" "$work/err" 2>/dev/null; then
            show "${green}✓${reset}" "$detail"
            : > "$work/next"
            n=$((n + 1)) title=$after boundary=
        fi
        completions
        if [ -n "$tty" ]; then
            case $((i % 4)) in 0) frame=◇ ;; 2) frame=◆ ;; *) frame=◈ ;; esac
            line=$($live)
            # Without wrapping, so the line is one row whatever the width and the next pulse clears it.
            printf '\033[?7l\r\033[J%s%s%s %s/%s  %s%s\r\033[?7h' "$orange" "$frame" "$reset" "$n" "$total" "$title" "${line:+  $dim$line$reset}"
        fi
        i=$((i + 1)); sleep 0.12
    done
}
n='' pulsing='' boundary='' detail='' after=''
# Starts step N, TITLE, pulsing with the detail its function LIVE prints.
begin() {
    n=$1 title=$2 live=${3:-}
    rm -f "$work/stop" "$work/next"
    (trap - EXIT HUP INT TERM; pulse) & pulsing=$!
}
stop() {
    [ -n "$pulsing" ] || return 0
    : > "$work/stop"; wait "$pulsing" || :; pulsing=
    # The boundary may show after the pulse last looked.
    if [ -e "$work/next" ]; then
        n=$((n + 1)) title=$after
    elif [ -n "$boundary" ] && grep -qx "$boundary" "$work/err" 2>/dev/null; then
        show "${green}✓${reset}" "$detail"
        n=$((n + 1)) title=$after
    fi
    completions
}
tick() { stop; show "${green}✓${reset}" "$1"; }
# Forward each readiness record once, including records written after the last pulse.
completions() {
    [ "$n" = 5 ] && [ -f "$work/err" ] || return 0
    seen=$(cat "$work/reported" 2>/dev/null) || seen=0
    sed -n '/^✓ Restarted session /p; /^✗ Session .* did not come back$/p' "$work/err" |
        (count=0; while IFS= read -r record; do
            count=$((count + 1))
            [ "$count" -gt "$seen" ] || continue
            printf '%s%s\n' "$clear" "$record"
            printf '%s\n' "$count" > "$work/reported"
        done)
}
# New releases report readiness; retain progress from older releases too.
restarting() {
    sed -n 's/^Restarting \(.* ([0-9]* of [0-9]*)\)$/\1/p; s/^✓ \(Restarted session .*\)$/\1/p; s/^✗ \(Session .* did not come back\)$/\1/p' "$work/err" 2>/dev/null | tail -n 1
}
megabytes() { set -- "$(($1 / 100000))"; printf '%d.%d' "$(($1 / 10))" "$(($1 % 10))"; }
size() { wc -c < "$1" | tr -d ' '; }
# What the archive has of the size the server gave, while the server gave one.
progress() {
    total_size=$(tail -n 1 "$work/length" 2>/dev/null) || total_size=
    [ -n "$total_size" ] && [ -f "$work/archive" ] || return 0
    printf '%s of %s MB' "$(megabytes "$(size "$work/archive")")" "$(megabytes "$total_size")"
}
fetch() {
    curl -fsIL "$base/$version/$1" 2>/dev/null | sed -n 's/^[Cc]ontent-[Ll]ength: *\([0-9][0-9]*\).*/\1/p' > "$work/length" || :
    curl -fsL "$base/$version/$1" -o "$work/archive"
}
base=${KARMA_RELEASE_URL:-$releases}
dest=${KARMA_INSTALL_DIR:-$HOME/.local/bin}
version=
analytics 'done' started
work=$(mktemp -d) || { analytics install_failed workspace_unavailable; exit 1; }
trap 'stop; rm -rf "$work"' EXIT
trap 'analytics install_failed interrupted; exit 1' HUP INT TERM
curl -fsL "$base/latest" -o "$work/latest" || fail 'Could not reach the Karma Yoga CLI releases. Check your internet connection, then try again.' latest_unreachable
version=$(cat "$work/latest") || fail 'The Karma Yoga CLI release version is invalid.' invalid_version
case "$version" in ''|.*|*[!a-zA-Z0-9.-]*) fail 'The Karma Yoga CLI release version is invalid.' invalid_version ;; esac
first='' total=5 doing='Updating to' finished=Updated
[ -e "$dest/karma" ] || first=1 total=4 doing=Installing finished=Installed
printf '%s◆%s  %sKarma Yoga CLI%s\n   %s%s %s%s\n\n' "$orange" "$reset" "$bold" "$reset" "$dim" "$doing" "$version" "$reset"
begin 1 'Check platform'
case "$(uname -s)" in
    Darwin)
        platform=macos
        # The system tar, as the updater uses: a GNU tar earlier on PATH cannot read the XZ dev archives.
        tar=/usr/bin/tar
        case "$(uname -m)" in
            arm64) arch=arm64 about='macOS · Apple Silicon' ;;
            x86_64) arch=x86_64 about='macOS · Intel' ;;
            *) fail 'Karma Yoga CLI supports macOS on arm64 and x86_64.' unsupported_arch ;;
        esac
        ;;
    Linux)
        platform=linux
        tar=tar
        case "$(uname -m)" in
            x86_64|amd64) arch=x86_64 ;;
            aarch64|arm64) arch=aarch64 ;;
            *) fail 'Karma Yoga CLI supports Linux on x86_64 and aarch64.' unsupported_arch ;;
        esac
        about="Linux · $arch" ;;
    MINGW*|MSYS*|CYGWIN*) fail 'On Windows, install Karma Yoga CLI inside WSL2 using the Linux installer.' unsupported_os ;;
    *) fail 'Karma Yoga CLI supports macOS and Linux. On Windows, install it inside WSL2.' unsupported_os ;;
esac
[ "$releases" != https://dev.karmayogaapp.com ] || [ "$platform" = macos ] || fail 'Karma Yoga CLI dev builds are available on macOS only.' unsupported_os
analytics 'done' platform_detected
tick "$about"
begin 2 'Download release' progress
name="karma-$version-$platform-$arch$suffix.tar.gz"
if ! fetch "$name"; then
    [ "$platform" = macos ] && [ "$arch" != universal ] || fail 'Could not download Karma Yoga CLI.' download_failed
    # Older releases have only a universal archive.
    name="karma-$version-macos-universal$suffix.tar.gz"
    fetch "$name" || fail 'Could not download Karma Yoga CLI.' download_failed
fi
analytics 'done' downloaded
tick "$(megabytes "$(size "$work/archive")") MB"
begin 3 'Verify download'
curl -fsL "$base/$version/$name.sha256" -o "$work/checksum" || fail 'Could not download the Karma Yoga CLI checksum.' checksum_unavailable
read -r digest filename rest < "$work/checksum" || fail 'The Karma Yoga CLI checksum is invalid.' checksum_invalid
[ "$filename" = "$name" ] && [ -z "$rest" ] && [ "${#digest}" = 64 ] || fail 'The Karma Yoga CLI checksum is invalid.' checksum_invalid
case "$digest" in *[!a-fA-F0-9]*) fail 'The Karma Yoga CLI checksum is invalid.' checksum_invalid ;; esac
if command -v sha256sum >/dev/null 2>&1; then
    actual=$(sha256sum "$work/archive") || fail 'Could not verify the Karma Yoga CLI checksum.' checksum_failed
else
    actual=$(shasum -a 256 "$work/archive") || fail 'Could not verify the Karma Yoga CLI checksum.' checksum_failed
fi
[ "${actual%% *}" = "$digest" ] || fail 'The Karma Yoga CLI download failed its checksum check. Run the installer again. If it happens again, contact hello@karmayogaapp.com.' checksum_failed
analytics 'done' checksum_verified
[ "$("$tar" -tzf "$work/archive" 2>/dev/null)" = karma ] || fail 'The Karma Yoga CLI release archive is invalid.' archive_invalid
"$tar" -xzf "$work/archive" -C "$work" 2>/dev/null || fail 'Could not extract Karma Yoga CLI.' extract_failed
[ -f "$work/karma" ] && [ ! -L "$work/karma" ] || fail 'The Karma Yoga CLI release binary is invalid.' binary_invalid
analytics 'done' extracted
tick ''
shown=$dest
physical_home=$(cd "$HOME" 2>/dev/null && pwd -P) || physical_home=$HOME
for display_home in "$HOME" "$physical_home"; do
    case "$dest" in "$display_home"|"$display_home"/*) shown="~${dest#"$display_home"}"; break ;; esac
done
# Karma replaces the executable and watcher, keeping a compatible session server running. Otherwise
# it restarts sessions on their conversations, reporting progress on stderr.
detail="$shown/karma" after='Restart sessions'
[ -n "$first" ] || boundary='Restarting [0-9][0-9]* sessions*'
begin 4 'Install executable' restarting
[ ! -d "$dest/karma" ] || fail 'The Karma Yoga CLI install path is a directory.' install_path_is_directory
if ! KARMA_INSTALL_NOTICE_FD=3 "$work/karma" update --install "$dest/karma" --json 3>&1 > "$work/out" 2> "$work/err"; then
    stop
    # karma's error as it gave it, unwrapped from its JSON, after a sentence naming the product.
    error=$(tail -n 1 "$work/err" | sed 's/^{"error":"\(.*\)"}$/\1/; s/\\"/"/g; s/\\\\/\\/g; s/\.$//')
    reason=restart_failed
    if [ "$n" = 4 ]; then
        reason=install_failed
        if [ -d "$dest" ] && [ ! -w "$dest" ]; then reason=install_dir_not_writable; fi
        case "$error" in *'Permission denied'*|*'Read-only file system'*) reason=install_dir_not_writable ;; esac
    fi
    case "$error" in *'Karma Yoga CLI'*) fail "$error." "$reason" ;; esac
    if [ "$n" = 4 ]; then fail "Karma Yoga CLI could not finish the installation. $error." "$reason"; fi
    fail "Karma Yoga CLI was installed, but restarting its sessions failed. $error." "$reason"
fi
analytics 'done' installed
stop
installed_dir=$dest
case "$installed_dir" in /*) ;; *) installed_dir=$(pwd -P)/$installed_dir ;; esac
record_binary "$installed_dir/karma"
if grep -q '"state":"started"' "$work/out"; then
    cat "$work/out"
    exit 0
fi
# This build was installed already and the server runs it, so karma changed nothing.
current=; ! grep -q '"state":"up to date"' "$work/out" || current=1
[ -n "$current" ] || [ "$n" = 5 ] || tick "$detail"
if [ -z "$first" ] && grep -q '"restarted":false' "$work/out" && grep -q '"runtime_version":' "$work/out"; then
    n=5 title='Keep sessions running'
    retained=$(sed -n 's/.*"runtime_version":"\([^"]*\)".*/\1/p' "$work/out")
    tick "Runtime $retained retained; agents kept running"
elif [ -z "$first$current" ]; then
    n=5 title=$after
    resumed=$(tr '{' '\n' < "$work/out" | sed -n 's/.*"session":"\([^"]*\)".*/\1/p' | sort -u | wc -l | tr -d ' ')
    case "$resumed" in
        0) tick 'No sessions were running.' ;;
        1) tick '1 session restarted on its conversations' ;;
        *) tick "$resumed sessions restarted on their conversations" ;;
    esac
fi
if [ -n "$tty" ]; then
    columns=$(stty size < /dev/tty 2>/dev/null) || columns=
    columns=${columns#* } rule='' i=0
    case "$columns" in ''|*[!0-9]*) columns=60 ;; esac
    while [ "$i" -lt "$columns" ]; do rule="${rule}─" i=$((i + 1)); done
    printf '%s%s%s\n' "$dim" "$rule" "$reset"
fi
if [ -n "$current" ]; then
    printf '\n%s✓%s Karma Yoga CLI %s is up to date.\n' "$green" "$reset" "$version"
else
    printf '\n%s%s✓ %s successfully%s\n\n' "$green" "$bold" "$finished" "$reset"
    printf '%sVersion%s   %s\n%sLocation%s  %s\n' "$dim" "$reset" "$version" "$dim" "$reset" "$shown/karma"
fi
path=; case ":$PATH:" in *":$dest:"*) ;; *) path=1 ;; esac
[ -z "$path$first" ] || echo
if [ -n "$path" ]; then
    path_dir=$(printf '%s\n' "$shown" | sed 's/[\\$`"]/\\&/g')
    case "$shown" in \~|\~/*) path_dir="\$HOME${path_dir#\~}" ;; esac
    # shellcheck disable=SC2016 # PATH expands when the shell runs the line.
    line=$(printf 'export PATH="%s:$PATH"' "$path_dir")
    # The rc file new terminals read, written once. This shell's PATH stays as it was.
    rc=
    case "${SHELL:-}" in
        *zsh) rc=${ZDOTDIR:-$HOME}/.zshrc ;;
        *bash)
            rc=$HOME/.bashrc
            if [ "$platform" = macos ]; then
                # Terminal opens login shells, which read the first of these that exists.
                for rc in "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile"; do [ ! -e "$rc" ] || break; done
                [ -e "$rc" ] || rc=$HOME/.bash_profile
            fi ;;
    esac
    # A PATH assignment that already has the whole directory, in any of its spellings.
    dirs=$(printf '%s\n' "$dest" "$path_dir" "$shown" | sed 's/[][\.*^$+?(){}|]/\\&/g' | paste -sd '|' -)
    added=
    if [ -n "$rc" ] && { grep -Eq "^[[:space:]]*(export[[:space:]]+)?PATH=(.*[:\"'])?($dirs)([:\"'].*)?\$" "$rc" 2>/dev/null || {
        # On its own line, even when the file's last line has no newline.
        end=; [ ! -s "$rc" ] || [ -z "$(tail -c 1 "$rc")" ] || end='\n'
        printf '%b%s\n' "$end" "$line" 2>/dev/null >> "$rc" && added=1; }; }; then
        case "$rc" in "$HOME"/*) rc="~${rc#"$HOME"}" ;; esac
        if [ -n "$added" ]; then
            printf 'Added %s to your PATH in %s, so new terminals find karma.\n' "$shown" "$rc"
        else
            printf '%s already adds %s to your PATH, so new terminals find karma.\n' "$rc" "$shown"
        fi
        # This shell's PATH does not have the directory either way.
        case "$rc" in *[!A-Za-z0-9_./~+-]*)
            source_rc=$(printf '%s\n' "$rc" | sed 's/[\\$`"]/\\&/g')
            case "$rc" in \~|\~/*) source_rc="\$HOME${source_rc#\~}" ;; esac
            rc="\"$source_rc\"" ;;
        esac
        init="source $rc, then $init"
    else
        printf 'Add %s%s%s to your shell profile.\n' "$bold" "$line" "$reset"
        # Without a PATH line, run karma by its path, quoted when the path needs it.
        case "$shown" in *[!A-Za-z0-9_./~+-]*) init="\"$path_dir/karma\"${init#karma}" ;; *) init=$shown/$init ;; esac
    fi
fi
if [ -n "$first" ]; then printf 'Run %s%s%s to set up your agents with Karma Yoga CLI\n' "$bold" "$init" "$reset"; fi
