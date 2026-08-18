# Dynamic fish completions for Apple's `container` CLI.
#
# This file is ADDITIVE: it layers on top of Apple's vendor completions
# (/opt/homebrew/share/fish/vendor_completions.d/container.fish), which already
# provide every flag/option description and the static subcommand-name
# positionals. This file adds the two things the vendor file lacks:
#
#   1. Dynamic completions for entity arguments (container IDs, image
#      references, volume/network/machine/registry/DNS-domain names), generated
#      by shelling out to `container <group> list -q`.
#   2. Value completions for options the generator left empty (`--scheme`,
#      `--progress`, `--arch`, `--os`, `--home-mount`, `--network`, `--name`,
#      `--volume`).
#
# It deliberately reuses the vendor's condition helpers
# (`__container_should_offer_completions_for_positional` and
# `__container_should_offer_completions_for_flags_or_options`) so it does not
# reimplement command-line parsing or option-value skipping. Options are
# redeclared WITHOUT `-d` so fish keeps the vendor's descriptions (verified)
# while adding the value lists; the option-name entry stays deduplicated.
#
# ── source Apple's vendor completions ───────────────────────────────────────
# fish autoloads only the FIRST container.fish on $fish_complete_path and stops;
# it does NOT merge all matching files. Because this file lives in
# ~/.config/fish/completions (which sorts earlier than the vendor dir), it would
# shadow the vendor file entirely, so the vendor's helper functions
# (__container_should_offer_completions_for_*) and flag-description rules would
# never load — producing "Unknown command" errors on TAB. Source the vendor file
# ourselves so both sets of rules coexist.
set -l __cd_self (status current-filename)
set -l __cd_sourced_vendor 0
for __cd_dir in $fish_complete_path
    set -l __cd_cand $__cd_dir/container.fish
    # `-ef` follows symlinks, so the Homebrew vendor symlink is matched correctly
    # and is excluded only if it resolves to the very same file as this one.
    if test -f $__cd_cand; and not test $__cd_cand -ef $__cd_self
        source $__cd_cand
        set __cd_sourced_vendor 1
        break
    end
end
# If the vendor file is absent (formula not installed), define falsy stubs so our
# `-n` conditions no-op cleanly instead of raising "Unknown command".
if not functions -q __container_should_offer_completions_for_positional
    function __container_should_offer_completions_for_positional; return 1; end
end
if not functions -q __container_should_offer_completions_for_flags_or_options
    function __container_should_offer_completions_for_flags_or_options; return 1; end
end

# ── cached list fetcher ─────────────────────────────────────────────────────
# __cd_cached <key> <ttl-seconds> <cmd...>
# Runs <cmd> once, caches its stdout lines in a global var for <ttl> seconds,
# and echoes the cached lines. Keeps repeated TAB presses fast.
function __cd_cached
    set -l key $argv[1]
    set -l ttl $argv[2]
    set -l cmd $argv[3..]
    set -l varname __cd_cache_$key
    set -l tsname __cd_cache_ts_$key
    set -l now (date +%s)
    # Emit each cached line on its own line. A `for` loop iterates zero
    # times over an empty list, which avoids `printf '%s\n'` emitting a
    # spurious blank line (and thus a phantom empty completion) when a list
    # is empty (e.g. no volumes).
    if set -q $varname; and set -q $tsname; and test (math $now - $$tsname) -lt $ttl
        for line in $$varname
            echo $line
        end
        return
    end
    set -g $varname ($cmd 2>/dev/null)
    set -g $tsname $now
    for line in $$varname
        echo $line
    end
end

# ── entity list helpers ─────────────────────────────────────────────────────
function __cd_containers      ; __cd_cached containers      5 container list -q ; end
function __cd_containers_all  ; __cd_cached containers_all  5 container list -aq ; end
function __cd_images          ; __cd_cached images          5 container image list -q ; end
function __cd_volumes         ; __cd_cached volumes         5 container volume list -q ; end
function __cd_networks        ; __cd_cached networks        5 container network list -q ; end
function __cd_machines        ; __cd_cached machines        5 container machine list -q ; end
function __cd_registries      ; __cd_cached registries      5 container registry list -q ; end
function __cd_dns_domains     ; __cd_cached dns_domains     5 container system dns list -q ; end
# `container:path` candidates for `container copy`.
function __cd_container_paths ; for c in (__cd_containers); printf '%s:\n' $c; end ; end
# `volume:` mount candidates for `--volume`/`-v`.
function __cd_volume_mounts   ; for v in (__cd_volumes); printf '%s:\n' $v; end ; end

# ── containers (IDs/names) ──────────────────────────────────────────────────
complete -c container -n '__container_should_offer_completions_for_positional "container delete" -ge 1' -fa '(__cd_containers_all)'
complete -c container -n '__container_should_offer_completions_for_positional "container exec" -eq 1'   -fa '(__cd_containers)'
complete -c container -n '__container_should_offer_completions_for_positional "container export" -eq 1' -fa '(__cd_containers_all)'
complete -c container -n '__container_should_offer_completions_for_positional "container inspect" -ge 1' -fa '(__cd_containers_all)'
complete -c container -n '__container_should_offer_completions_for_positional "container kill" -ge 1'   -fa '(__cd_containers)'
complete -c container -n '__container_should_offer_completions_for_positional "container logs" -eq 1'   -fa '(__cd_containers_all)'
complete -c container -n '__container_should_offer_completions_for_positional "container start" -eq 1' -fa '(__cd_containers_all)'
complete -c container -n '__container_should_offer_completions_for_positional "container stats" -ge 1'  -fa '(__cd_containers)'
complete -c container -n '__container_should_offer_completions_for_positional "container stop" -ge 1'   -fa '(__cd_containers)'
complete -c container -n '__container_should_offer_completions_for_positional "container copy" -eq 1'   -fa '(__cd_container_paths)'
complete -c container -n '__container_should_offer_completions_for_positional "container copy" -eq 2'   -fa '(__cd_container_paths)'

# ── images (references) ─────────────────────────────────────────────────────
complete -c container -n '__container_should_offer_completions_for_positional "container run" -eq 1'            -fa '(__cd_images)'
complete -c container -n '__container_should_offer_completions_for_positional "container create" -eq 1'         -fa '(__cd_images)'
complete -c container -n '__container_should_offer_completions_for_positional "container image delete" -ge 1'    -fa '(__cd_images)'
complete -c container -n '__container_should_offer_completions_for_positional "container image inspect" -ge 1'   -fa '(__cd_images)'
complete -c container -n '__container_should_offer_completions_for_positional "container image push" -eq 1'      -fa '(__cd_images)'
complete -c container -n '__container_should_offer_completions_for_positional "container image save" -ge 1'     -fa '(__cd_images)'
complete -c container -n '__container_should_offer_completions_for_positional "container image tag" -eq 1'       -fa '(__cd_images)'
complete -c container -n '__container_should_offer_completions_for_positional "container machine create" -eq 1' -fa '(__cd_images)'

# ── volumes ─────────────────────────────────────────────────────────────────
complete -c container -n '__container_should_offer_completions_for_positional "container volume delete" -ge 1'  -fa '(__cd_volumes)'
complete -c container -n '__container_should_offer_completions_for_positional "container volume inspect" -ge 1'  -fa '(__cd_volumes)'

# ── networks ────────────────────────────────────────────────────────────────
complete -c container -n '__container_should_offer_completions_for_positional "container network delete" -ge 1'  -fa '(__cd_networks)'
complete -c container -n '__container_should_offer_completions_for_positional "container network inspect" -ge 1' -fa '(__cd_networks)'

# ── machines ────────────────────────────────────────────────────────────────
complete -c container -n '__container_should_offer_completions_for_positional "container machine delete" -eq 1'      -fa '(__cd_machines)'
complete -c container -n '__container_should_offer_completions_for_positional "container machine inspect" -eq 1'     -fa '(__cd_machines)'
complete -c container -n '__container_should_offer_completions_for_positional "container machine logs" -eq 1'        -fa '(__cd_machines)'
complete -c container -n '__container_should_offer_completions_for_positional "container machine stop" -eq 1'       -fa '(__cd_machines)'
complete -c container -n '__container_should_offer_completions_for_positional "container machine set-default" -eq 1' -fa '(__cd_machines)'

# ── registries / DNS domains ─────────────────────────────────────────────────
complete -c container -n '__container_should_offer_completions_for_positional "container registry logout" -eq 1' -fa '(__cd_registries)'
complete -c container -n '__container_should_offer_completions_for_positional "container system dns delete" -eq 1' -fa '(__cd_dns_domains)'

# ── `container machine set` setting keys ─────────────────────────────────────
complete -c container -n '__container_should_offer_completions_for_positional "container machine set" -ge 1' -fa 'cpus= memory= home-mount= virtualization= kernel='

# ── option value completions ────────────────────────────────────────────────
# Redeclare each option (without -d) to supply values; the vendor's
# description is retained and the option-name entry stays deduplicated. The
# `-n` condition mirrors the vendor's form (flag-name for non-repeating
# options, bare for repeating options) so non-repeating semantics are preserved.

# --scheme  (http, https, auto)
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container run" scheme'             -l scheme -rfka 'http https auto'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container create" scheme'          -l scheme -rfka 'http https auto'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image pull" scheme'      -l scheme -rfka 'http https auto'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image push" scheme'      -l scheme -rfka 'http https auto'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container registry login" scheme'  -l scheme -rfka 'http https auto'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container machine create" scheme'  -l scheme -rfka 'http https auto'

# --progress  (run/create/pull/push/machine: auto none ansi plain color; build: auto plain tty)
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container run" progress'            -l progress -rfka 'auto none ansi plain color'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container create" progress'         -l progress -rfka 'auto none ansi plain color'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image pull" progress'     -l progress -rfka 'auto none ansi plain color'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image push" progress'     -l progress -rfka 'auto none ansi plain color'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container machine create" progress' -l progress -rfka 'auto none ansi plain color'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container build" progress'          -l progress -rfka 'auto plain tty'

# --arch / -a  (arm64, amd64). build is repeating (bare condition); kernel set order matches its help.
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container run" a arch'             -s a -l arch -rfka 'arm64 amd64'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container create" a arch'          -s a -l arch -rfka 'arm64 amd64'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image pull" a arch'      -s a -l arch -rfka 'arm64 amd64'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image push" a arch'      -s a -l arch -rfka 'arm64 amd64'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image save" a arch'      -s a -l arch -rfka 'arm64 amd64'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container machine create" a arch'  -s a -l arch -rfka 'arm64 amd64'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container system kernel set" arch' -l arch -rfka 'amd64 arm64'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container build"'                  -s a -l arch -rfka 'arm64 amd64'

# --os  (linux). build is repeating (bare condition).
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container run" os'             -l os -rfka 'linux'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container create" os'          -l os -rfka 'linux'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image pull" os'      -l os -rfka 'linux'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image push" os'      -l os -rfka 'linux'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container image save" os'      -l os -rfka 'linux'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container machine create" os'  -l os -rfka 'linux'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container build"'              -l os -rfka 'linux'

# --home-mount  (machine create: ro, rw, none)
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container machine create" home-mount' -l home-mount -rfka 'ro rw none'

# --network  (run/create: existing networks). Repeating -> bare condition.
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container run"'    -l network -rfka '(__cd_networks)'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container create"' -l network -rfka '(__cd_networks)'

# --volume / -v  (run/create: existing volumes as `name:`). Repeating -> bare condition.
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container run"'    -s v -l volume -rfka '(__cd_volume_mounts)'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container create"' -s v -l volume -rfka '(__cd_volume_mounts)'

# --name / -n  (machine run/set: existing machines). Non-repeating -> flag-name condition.
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container machine run" n name' -s n -l name -rfka '(__cd_machines)'
complete -c container -n '__container_should_offer_completions_for_flags_or_options "container machine set" n name'  -s n -l name -rfka '(__cd_machines)'
