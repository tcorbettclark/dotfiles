if status --is-login
    # For brew
    fish_add_path -P /opt/homebrew/bin
    brew shellenv fish | source

    # Add standard unix paths
    fish_add_path -P /usr/local/sbin /usr/sbin /sbin /usr/local/bin /usr/bin /bin

    # Add path to keg-only brew-installed curl and sqlite
    fish_add_path -P (brew --prefix)/opt/curl/bin
    fish_add_path -P (brew --prefix)/opt/sqlite/bin

    # Add path to anything I have installed locally (e.g. by `uv tool`)
    fish_add_path -P /Users/tcorbettclark/.local/bin

    # Add path for "global" bun installs
    fish_add_path -P /Users/tcorbettclark/.bun/bin

    # If necessary, set the library path and dynamic library path.
    # set -x -g LD_LIBRARY_PATH (brew --prefix)/opt/curl/lib (brew --prefix)/lib /usr/lib /lib
    # set -x -g DYLD_LIBRARY_PATH $LD_LIBRARY_PATH

    # For uv
    uv generate-shell-completion fish | source
end

# Make starfish manage the prompt always.
starship init fish | source
