if status --is-login
    switch (uname)
        case Darwin
            # Homebrew.
            if test -d /opt/homebrew
                /opt/homebrew/bin/brew shellenv fish | source
            end

            # Standard unix paths.
            fish_add_path -P /usr/local/sbin /usr/sbin /sbin /usr/local/bin /usr/bin /bin

            # Keg-only brew-installed curl and sqlite (shadow the system ones).
            fish_add_path -P (brew --prefix)/opt/curl/bin
            fish_add_path -P (brew --prefix)/opt/sqlite/bin
        case Linux
            # Homebrew is still useful on Linux, even if apt is preferred.
            if test -d /home/linuxbrew/.linuxbrew
                /home/linuxbrew/.linuxbrew/bin/brew shellenv fish | source
            end

            # Standard unix paths.
            fish_add_path -P /usr/local/sbin /usr/sbin /sbin /usr/local/bin /usr/bin /bin
    end

    # Local user bins — same on both OSes, via $HOME not a hardcoded path.
    # Added last so they take precedence (matches the previous behaviour).
    fish_add_path -P $HOME/.local/bin
    fish_add_path -P $HOME/.bun/bin

    # uv shell completions, only when uv is actually installed.
    if type -q uv
        uv generate-shell-completion fish | source
    end
end

# Make starship manage the prompt if installed.
if type -q starship
    starship init fish | source
end
