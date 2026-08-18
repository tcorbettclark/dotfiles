# Fish abbreviations that expand Apple `container` CLI subcommand aliases to
# their canonical names on space/enter, so the canonical-name completion rules
# (both Apple's vendor completions and the dynamic ones in
# fish-completions/container.fish) take over from there.
#
#   type:  container rm <space>
#   becomes:  container delete <space>   -> then TAB gives container IDs
#
# `--command container` scopes each abbreviation so it only fires when the token
# is an argument to `container`. Verified behavior:
#   - Fires at any depth, so `container image rm` / `container volume rm` / …
#     all expand to `… delete` from a single `rm` rule.
#   - Does NOT fire for other commands (`other rm` stays) nor for the `--rm`
#     flag token (it matches whole tokens, and `--rm` != `rm`).
#   - Does NOT fire under wrappers like `sudo container rm` — fish's
#     `--command` matches the leading command (`sudo`), not `container`. If
#     you need that, mirror these rules with `--command sudo` (etc.), or switch
#     to a single `--function` abbreviation that inspects the whole line.
#
# CAVEAT — single-letter aliases (i v m r n s) are aggressive: they expand
# whenever a bare matching token appears as an argument to `container`,
# including as an option VALUE (e.g. `container run --user r<space>` would
# become `--user registry`). The multi-char aliases (rm cp ls) carry no such
# risk. If the single-letter ones ever bite you, comment them out.
#
# Install: copy or symlink to ~/.config/fish/conf.d/ (autoloaded at shell start).

abbr -a rm --command container delete
abbr -a cp --command container copy
abbr -a ls --command container list
abbr -a i  --command container image
abbr -a v  --command container volume
abbr -a m  --command container machine
abbr -a r  --command container registry
abbr -a n  --command container network
abbr -a s  --command container system