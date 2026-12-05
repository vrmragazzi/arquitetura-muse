#!/bin/sh
set -eu

machine=htch-runtime
bootstrap_watcher_pid=

queue_runtime_cell_bootstrap_phase() {
    "/opt/hatch/bin/spawnd" queue-runtime-cell-bootstrap \
        --jarvis-home "/home/hatch" \
        --phase "$1" \
        --status "$2" \
        --started-at-ms "$3" \
        --completed-at-ms "$4" || true
}

start_runtime_cell_bootstrap_watcher() {
    "/opt/hatch/bin/spawnd" watch-runtime-cell-bootstrap \
        --jarvis-home "/home/hatch" >/dev/null 2>&1 &
    bootstrap_watcher_pid=$!
}

stop_launch_watchers() {
    if [ -n "$bootstrap_watcher_pid" ]; then
        kill "$bootstrap_watcher_pid" >/dev/null 2>&1 || true
        wait "$bootstrap_watcher_pid" >/dev/null 2>&1 || true
        bootstrap_watcher_pid=
    fi
}

trap 'stop_launch_watchers' EXIT INT TERM

start_runtime_cell_bootstrap_watcher

rootfs=$("/opt/hatch/runtime-cell/resolve-rootfs-path.sh" "/var/lib/hatch-runtime/rootfs")
echo "runtime-cell launch: using rootfs at $rootfs" >&2

# Image support is independent of the product gate. A generic bundle build
# has no HBI rootfs, so stage on the host at every launch. Only ENOENT means
# legacy no-policy Chrome; inaccessible/malformed sources abort before nspawn.
#
# The image's own policy path is NOT the bind source. Every directory below
# the HBI rootfs is owned by the browser cell's in-cell root, and nspawn
# follows a symlinked bind source, so naming that path here would resolve it
# a second time as host root and let the cell swap a verified file for a
# symlink to any host file. `fsop stage-file` instead copies the bytes out of
# the very descriptor it verified, into this root-owned per-boot directory,
# and the staged copy is what gets bound. `absent` also clears any copy an
# earlier boot staged, so a vanished source can never bind stale bytes.
policy_file="/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt"
policy_staged_file="/run/hatch/runtime-cell/browser-webgl-allowed-domains.txt"
policy_presence="$("/opt/hatch/bin/spawnd" fsop stage-file \
    --root "/var/lib/hatch-browser/rootfs-base" --path "usr/share/hatch/chromium/webgl-allowed-domains.txt" \
    --staged-root "/run/hatch/runtime-cell" \
    --staged-path "browser-webgl-allowed-domains.txt")"
case "$policy_presence" in
    staged|absent) ;;
    *) echo "runtime-cell launch: invalid Chromium policy staging result" >&2; exit 1 ;;
esac
# --settings=override would discard a command-line --bind-ro addition. Extend
# the existing upload-store overlay instead; its private mount namespace keeps
# the installed config unchanged, and each new launch starts from that config.
if [ "$policy_presence" = staged ] || [ -e /usr/lib/hatch/upload-store-home.tmpfiles ]; then
    (
        image_bind_config="$(mktemp /run/hatch/runtime-cell/image-binds-nspawn.XXXXXX)"
        trap 'rm -f "$image_bind_config"' EXIT
        nspawn_config="/etc/systemd/nspawn/$machine.nspawn"
        cat "$nspawn_config" > "$image_bind_config"
        printf '\n[Files]\n' >> "$image_bind_config"
        if [ -e /usr/lib/hatch/upload-store-home.tmpfiles ]; then
            printf 'BindReadOnly=/run/hatch/upload-store\n' >> "$image_bind_config"
        fi
        if [ "$policy_presence" = staged ]; then
            # Source is the staged root-owned copy; destination keeps the
            # in-cell path every consumer already reads.
            printf 'BindReadOnly=%s:%s\n' "$policy_staged_file" "$policy_file" \
                >> "$image_bind_config"
        fi
        mount --bind "$image_bind_config" "$nspawn_config"
    )
fi

set -- \
    /usr/bin/systemd-nspawn \
    --quiet \
    --boot \
    --keep-unit \
    --settings=override \
    --directory="$rootfs" \
    --machine=htch-runtime

if /usr/bin/systemd-nspawn --help 2>&1 | grep -q -- '--private-users-ownership'; then
    # Use 'map' (ID-mapped mount) instead of 'auto' (recursive chown).
    # 'auto' recursively chowns the rootfs tree. The runtime cell instead keeps
    # a fixed PrivateUsers range and heals rootfs ownership explicitly before
    # boot, so 'map' preserves the guest view without mutating the on-disk tree
    # during every start. Requires systemd >= 252.
    set -- "$@" --private-users-ownership=map
else
    echo "systemd-nspawn lacks --private-users-ownership support; runtime cell rootfs ownership would be broken" >&2
    exit 1
fi

# --- Per-channel scoped workflow and connector-doc visibility ---------------
# Workflow and connector sources stay host-only until their independent channel
# manifests reveal them. Overlay the bind SOURCE before nspawn exposes it at
# /opt/hatch and binds its workflow tree at /opt/muse/skills: the cell's whole
# /opt/hatch is one bind of runtime-cell-exposed, so a mount under it would be
# shadowed. The unit's private mount namespace discards overlays at shutdown;
# only /run needs reset. JARVIS_CD_CHANNEL and the manifests are root-owned,
# outside the runtime cell.
_reveal_scoped_content() (
    content_kind=$1
    scope_manifest=$2
    scoped_src_dir="/opt/hatch/$content_kind-scoped"
    base_content_dir="/opt/hatch/runtime-cell-exposed/$content_kind"
    scoped_upper="/run/hatch/$content_kind-scoped-upper"
    scoped_work="/run/hatch/$content_kind-scoped-work"
    base_lower="/run/hatch/$content_kind-base-lower"
    extras=""
    if [ -s "$scope_manifest" ]; then
        while read -r channel rest; do
            case "$channel" in ''|'#'*) continue ;; esac
            if [ "$channel" = "${JARVIS_CD_CHANNEL:-}" ]; then
                extras="$extras ${rest%%#*}"
            fi
        done < "$scope_manifest"
    fi
    [ -n "$extras" ] || return 0

    # Every mutation is guarded. A failed reveal must leave base content intact
    # and allow boot, including when /run fills while copying the selected dirs.
    _assemble_content_overlay() {
        rm -rf "$scoped_upper" "$scoped_work" || return 1
        mkdir -p "$scoped_upper" "$scoped_work" || return 1
        for entry in $extras; do
            case "$entry" in
                .*|*[!a-zA-Z0-9_-]*) return 1 ;;
            esac
            if [ ! -d "$scoped_src_dir/$entry" ]; then
                echo "runtime-cell launch: unknown scoped $content_kind '$entry'; ignoring" >&2
                continue
            fi
            # A scope may add content, never replace a base directory.
            [ ! -e "$base_content_dir/$entry" ] || return 1
            [ ! -L "$scoped_src_dir/$entry" ] || return 1
            [ -d "$scoped_upper/$entry" ] || cp -a "$scoped_src_dir/$entry" "$scoped_upper/$entry" || return 1
        done
        chmod 0755 "$scoped_upper" || return 1
        [ -n "$(ls -A "$scoped_upper" 2>/dev/null)" ] || return 1
        [ -d "$base_content_dir" ] || return 1
        mkdir -p "$base_lower" || return 1
        mount --bind "$base_content_dir" "$base_lower" || return 1
        lower_mounted=1
        mount -t overlay overlay \
            -o "lowerdir=$base_lower,upperdir=$scoped_upper,workdir=$scoped_work" \
            "$base_content_dir" || return 1
    }
    lower_mounted=0
    if ! _assemble_content_overlay; then
        echo "runtime-cell launch: scoped $content_kind reveal failed; serving base content" >&2
        if [ "$lower_mounted" = 1 ]; then
            umount "$base_lower" 2>/dev/null || true
        fi
        rm -rf "$scoped_upper" "$scoped_work" 2>/dev/null || true
    fi
    return 0
)
_reveal_scoped_content workflow-skills "/opt/hatch/runtime-cell/workflow-skill-scopes.conf"
_reveal_scoped_content connectors "/opt/hatch/runtime-cell/connector-scopes.conf"
# ----------------------------------------------------------------------------

# --- Per-channel scoped-BINARY visibility (merged into /opt/hatch/bin via overlay) --
# INDEPENDENT of skills: bin-scopes.conf lists, per channel, which extension-CLI binaries to
# reveal (this does NOT read the workflow or connector scope confs and is not tied to any
# skill's visibility).
# Gated binaries ship host-only, FLAT, at /opt/hatch/bin-scoped/<binary> (bound nowhere into
# the cell). For the VM's JARVIS_CD_CHANNEL, overlay an empty placeholder per listed binary
# onto the cell bin bind SOURCE (runtime-cell-exposed/bin), then bind-mount each real binary
# read-only over its placeholder; the recursive /opt/hatch bind then serves one merged
# /opt/hatch/bin = core + revealed. Merged into the SINGLE bin (not a second PATH dir) so the
# daemon's hardcoded /opt/hatch/bin/<name> resolution and a bare-name exec both keep working.
# Nothing is copied: the placeholders are empty files and each bind serves the read-only
# source in place, so a revealed binary costs only evictable page cache, never tmpfs (locked
# RAM on a swapless guest).
#
# Fail CLOSED: nothing revealed, no bin-scoped tree, or an overlay/bind failure all leave the
# core bin untouched. Add-only (no whiteout). The build guard (_bin_scoped_plan.py) only checks
# that a gated name is a real staged extension CLI -- that is what keeps a core binary
# (hatch/spawnd/hatch-execd) from being gated and shadowed here. It deliberately does NOT
# cross-check whether a skill or jarvis-core path still uses the binary; carving one removes it
# on every non-revealing channel, so only newly-introduced CLIs should be gated.
#
# SCOPE: reveals binaries to the CELL for exec/PATH invocation. Privsep host-slice workers
# resolve their binary on the HOST via their systemd ExecStart and are provisioned separately.
scoped_bin_src_dir="/opt/hatch/bin-scoped"             # host-only, flat sources
base_bin_dir="/opt/hatch/runtime-cell-exposed/bin"     # bind source + overlay target
# /run/hatch is root-owned 0755, so no non-root principal can pre-create or rename the
# placeholder tree between our mkdir and the mount.
scoped_bin_names="/run/hatch/bin-scoped-names"
base_bin_lower="/run/hatch/bin-base-lower"
# NOTE: braced ${...} is reserved for spawnd template placeholders in this
# file; shell expansions here must stay brace-free.

# Migration hygiene: earlier revisions copied the revealed binaries into an overlay upper in
# /run tmpfs, briefly under /var/lib/hatch/bin-scoped, and then on the RV at
# /hatch/runtime-cell/bin-scoped. Clear all three (safe: this launcher's private mount
# namespace is fresh, so no live overlay references them; pre-RV the RV path is simply
# absent). Removable after one release cycle.
rm -rf /run/hatch/bin-scoped-upper /run/hatch/bin-scoped-work \
    /var/lib/hatch/bin-scoped /hatch/runtime-cell/bin-scoped 2>/dev/null || true

# No stale-overlay cleanup is needed, for the same reason as the skill reveal above:
# this unit gets a PRIVATE mount namespace per Exec* invocation, so a previous launch's
# overlay and binds died with its namespace and are not visible here. Only the placeholder
# dir can survive a previous launch in the same boot (it is on /run tmpfs), and it is
# recreated from scratch below.

# _bin_extras = this channel's revealed binaries (empty by default), from bin-scopes.conf.
# ACCUMULATE across every matching line (union) -- mirroring the build planner
# (_bin_scoped_plan.py), which unions a channel's lines.
_bin_extras=""
if [ -s "/opt/hatch/runtime-cell/bin-scopes.conf" ]; then
    while read -r _chan _rest; do
        case "$_chan" in
            ''|'#'*) continue ;;
        esac
        if [ "$_chan" = "${JARVIS_CD_CHANNEL:-}" ]; then
            _bin_extras="$_bin_extras ${_rest%%#*}"
        fi
    done < "/opt/hatch/runtime-cell/bin-scopes.conf"
fi
# No globbing from here through the reveal teardown below: channel names expand
# unquoted (intentional word-splitting), and a '*' token must not expand against
# the working directory. Restored after the teardown block.
set -f
_bin_extras="$(echo $_bin_extras)"   # collapse whitespace; a channel with no entries => empty

# Assemble the placeholder layer, overlay it onto the core cell bin, and bind each revealed
# binary over its placeholder. Same `set -eu` boot-safety concern as the skill reveal above:
# an unguarded mutation failure (rm/mkdir/touch on /run -- ENOSPC or EIO -- or a mount) would
# abort this launcher before `exec "$@"`, and since that exit status is not
# RestartPreventExitStatus, Restart=always would crash-loop the cell agent-less. Run the
# reveal in a helper whose every mutation is `|| return 1` guarded (invoked in the `if` below,
# which also disables `set -e` inside it): on ANY failure abandon the reveal, tear down
# partial state, and boot on the untouched core bin.
_reveal_scoped_binaries() {
    rm -rf "$scoped_bin_names" || return 1
    # Mode is load-bearing: with no upper, the merged /opt/hatch/bin root takes
    # its mode from this leftmost lower. Fix it explicitly instead of relying on
    # umask (a 0700 here would make every core binary unreachable in-cell while
    # every mount still succeeds).
    mkdir -m 0755 "$scoped_bin_names" || return 1
    _revealed=""
    # Intentional word-splitting; globbing is off (set -f above).
    # shellcheck disable=SC2086
    for _bin in $_bin_extras; do
        # Flat names only: anything with a '/' could escape the placeholder dir and
        # the bind target (the build planner enforces this too; belt and braces for
        # hand-edited confs on dev VMs).
        case "$_bin" in ''|.|..|*/*|*[*?[]*)
            echo "runtime-cell launch: channel lists invalid scoped binary name '$_bin'; ignoring" >&2
            continue
            ;;
        esac
        # Regular files only: a bind follows a symlink, which could surface an arbitrary
        # host path in the cell. TOCTOU note: check-then-bind races only against writers
        # of /opt/hatch/bin-scoped, which is root-only (dm-verity squashfs on image
        # boots) -- same shape as the old cp -a.
        if [ ! -e "$scoped_bin_src_dir/$_bin" ]; then
            echo "runtime-cell launch: channel lists unknown scoped binary '$_bin'; ignoring" >&2
        elif [ ! -f "$scoped_bin_src_dir/$_bin" ] || [ -L "$scoped_bin_src_dir/$_bin" ]; then
            echo "runtime-cell launch: scoped binary '$_bin' is not a regular file; ignoring" >&2
        else
            if [ ! -e "$scoped_bin_names/$_bin" ]; then
                : > "$scoped_bin_names/$_bin" || return 1
                _revealed="$_revealed $_bin"
            fi
            echo "runtime-cell launch: channel '${JARVIS_CD_CHANNEL:-<unset>}' reveals scoped binary '$_bin'" >&2
        fi
    done
    # Nothing to reveal (e.g. every listed binary was unknown), or no core bin to overlay:
    # serve the core bin rather than mount an empty overlay.
    [ -n "$_revealed" ] || return 1
    [ -d "$base_bin_dir" ] || return 1
    mkdir -p "$base_bin_lower" || return 1
    mount --bind "$base_bin_dir" "$base_bin_lower" || return 1
    # Read-only overlay (no upper): the leftmost layer wins, so a placeholder shadows a
    # same-named core binary exactly as the old upper copy did.
    mount -t overlay overlay \
        -o "ro,lowerdir=$scoped_bin_names:$base_bin_lower" \
        "$base_bin_dir" || return 1
    _bin_overlay_up=1
    # Per-file binds are made here, in the launcher's private namespace, BEFORE the cell
    # exists -- so bind-then-remount semantics are safe (unlike the post-propagation
    # grafts in rv_graft/cell_bridges.rs, which must be born read-only). util-linux
    # applies -o ro or fails the mount, which fails this reveal closed.
    # Intentional word-splitting; names are validated flat above.
    # shellcheck disable=SC2086
    for _bin in $_revealed; do
        mount --bind -o ro "$scoped_bin_src_dir/$_bin" "$base_bin_dir/$_bin" || return 1
    done
    echo "runtime-cell launch: merged $(ls -1 "$scoped_bin_names" | wc -l) scoped binary(ies) into /opt/hatch/bin for channel '${JARVIS_CD_CHANNEL:-<unset>}'" >&2
    return 0
}

_bin_overlay_up=""
if [ -z "$_bin_extras" ]; then
    echo "runtime-cell launch: no scoped binaries revealed for channel '${JARVIS_CD_CHANNEL:-<unset>}'" >&2
    rm -rf "$scoped_bin_names" 2>/dev/null || true
elif ! _reveal_scoped_binaries; then
    echo "runtime-cell launch: scoped bin reveal failed; core bin unchanged (fail-closed)" >&2
    # Tear down any partial binds/overlay so the core bin is served clean, then boot on core.
    # -R takes the per-binary binds with the overlay. Only unmount what this launch
    # mounted, and prove it: exit 78 (RestartPreventExitStatus -- parks the unit failed
    # instead of crash-looping) if the overlay is still up, so we never boot on an
    # unverified partial view.
    if [ -n "$_bin_overlay_up" ]; then
        umount -R "$base_bin_dir" 2>/dev/null || true
    fi
    umount "$base_bin_lower" 2>/dev/null || true
    if mountpoint -q "$base_bin_dir"; then
        echo "runtime-cell launch: scoped bin teardown FAILED, overlay still mounted; parking failed" >&2
        exit 78
    fi
    rm -rf "$scoped_bin_names" 2>/dev/null || true
fi
set +f  # restore globbing (was off for the reveal above).
# ----------------------------------------------------------------------------

exec "$@"
