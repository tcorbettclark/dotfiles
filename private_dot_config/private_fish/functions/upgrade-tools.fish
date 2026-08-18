function upgrade-tools --description 'Upgrade all brew, uv, npm, bun global packages'
    __tools_brew_upgrade
    __tools_uv_upgrade
    __tools_bun_upgrade
    __tools_npm_upgrade
end

function __tools_run_brew --description 'Echo command then run with brew colour preserved'
    set -l dim (set_color 8a8a8a)
    set -l rst (set_color normal)
    set -l cmd (string join ' ' -- $argv)
    echo $dim'$ brew '$cmd$rst
    set -l tmp (mktemp)
    env HOMEBREW_COLOR=1 HOMEBREW_NO_INSTALL_CLEANUP=1 brew $argv 2>&1 | sed -n '/^\s*$/!s/^/    /p' > $tmp
    if test -s $tmp
        cat $tmp
    else if contains -- upgrade $argv
        echo "    Already up-to-date."
    end
    rm -f $tmp
end

function __tools_run_uv --description 'Echo command then run with uv colour preserved'
    set -l dim (set_color 8a8a8a)
    set -l rst (set_color normal)
    set -l cmd (string join ' ' -- $argv)
    echo $dim'$ uv '$cmd$rst
    uv --color=always $argv 2>&1 | sed -n '/^\s*$/!s/^/    /p'
end

function __tools_run_bun --description 'Echo command then run with bun colour preserved'
    set -l dim (set_color 8a8a8a)
    set -l rst (set_color normal)
    set -l cmd (string join ' ' -- $argv)
    echo $dim'$ bun '$cmd$rst
    env FORCE_COLOR=1 BUN_INSTALL_NO_PROMPT=1 bun $argv 2>&1 | sed -n '/^\s*$/!s/^/    /p'
end

function __tools_run_npm --description 'Echo command then run with npm colour preserved'
    set -l dim (set_color 8a8a8a)
    set -l rst (set_color normal)
    set -l cmd (string join ' ' -- $argv)
    echo $dim'$ npm '$cmd$rst
    npm $argv --color=always 2>&1 | sed -n '/^\s*$/!s/^/    /p'
end

function __tools_brew_upgrade --description 'Upgrade all brew global packages'
    echo ""
    echo (set_color -o)(set_color cyan)"Upgrading brew packages"(set_color normal)
    echo (set_color cyan)"─────────────────────────"(set_color normal)

    __tools_run_brew update
    echo ""
    __tools_run_brew upgrade
    echo ""
    __tools_run_brew cleanup --prune=all --scrub --verbose
end

function __tools_uv_upgrade --description 'Upgrade all uv global tools'
    echo ""
    echo (set_color -o)(set_color magenta)"Upgrading uv tools"(set_color normal)
    echo (set_color magenta)"─────────────────────"(set_color normal)

    __tools_run_uv tool upgrade --all
    echo ""
    __tools_run_uv cache clean --force
end

function __tools_bun_upgrade --description 'Upgrade all bun global packages'
    echo ""
    echo (set_color -o)(set_color blue)"Upgrading bun packages"(set_color normal)
    echo (set_color blue)"──────────────────────────"(set_color normal)

    __tools_run_bun --global update --latest
    echo ""
    __tools_run_bun --global pm cache rm
end

function __tools_npm_upgrade --description 'Upgrade all npm global packages'
    echo ""
    echo (set_color -o)(set_color yellow)"Upgrading npm packages"(set_color normal)
    echo (set_color yellow)"──────────────────────────"(set_color normal)

    __tools_run_npm --global update --no-fund --no-audit
    echo ""
    __tools_run_npm cache clean --force
end
