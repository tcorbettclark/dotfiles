if status --is-login
    # OS-specific PATH setup. macOS uses Homebrew (brew shellenv sets
    # HOMEBREW_* and puts /opt/homebrew/bin on PATH); Debian uses apt, whose
    # tools already live under /usr, so only the local user bins need adding.
    switch (uname)
        case Darwin
            # Homebrew (Apple Silicon: /opt/homebrew; Intel: /usr/local).
            fish_add_path -P /opt/homebrew/bin
            brew shellenv fish | source

            # Standard unix paths.
            fish_add_path -P /usr/local/sbin /usr/sbin /sbin /usr/local/bin /usr/bin /bin

            # Keg-only brew-installed curl and sqlite (shadow the system ones).
            fish_add_path -P (brew --prefix)/opt/curl/bin
            fish_add_path -P (brew --prefix)/opt/sqlite/bin

            # If necessary, set the library path and dynamic library path.
            # set -x -g LD_LIBRARY_PATH (brew --prefix)/opt/curl/lib (brew --prefix)/lib /usr/lib /lib
            # set -x -g DYLD_LIBRARY_PATH $LD_LIBRARY_PATH
        case Linux
            # Debian/apt: standard unix paths (tools live under /usr).
            fish_add_path -P /usr/local/sbin /usr/sbin /sbin /usr/local/bin /usr/bin /bin
    end

    # Local user bins — same on both OSes, via $HOME not a hardcoded path.
    # Added last so they take precedence (matches the previous behaviour).
    fish_add_path -P $HOME/.local/bin
    fish_add_path -P $HOME/.bun/bin

    # uv shell completions, only when uv is actually installed (e.g. absent in
    # the container's base layer, or on a fresh host without uv).
    if type -q uv
        uv generate-shell-completion fish | source
    end
end

# Make starship manage the prompt always.
starship init fish | source
