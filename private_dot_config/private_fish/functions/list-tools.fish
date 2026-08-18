function list-tools --description 'List all brew, uv, npm, bun global packages'
    set -l f_brew (mktemp); __tools_brew_list > $f_brew
    set -l f_uv (mktemp); __tools_uv_list > $f_uv
    set -l f_bun (mktemp); __tools_bun_list > $f_bun
    set -l f_npm (mktemp); __tools_npm_list > $f_npm
    set -l merged (mktemp); jq -s 'add' $f_brew $f_uv $f_bun $f_npm > $merged
    rm -f $f_brew $f_uv $f_bun $f_npm

    if test (jq 'length' $merged) = "0"
        echo "  No global packages found."
    else
        __tools_render $merged
    end

    rm -f $merged
end

function __tools_render --description 'Render JSON package file as aligned coloured output'
    set -l json_file $argv[1]
    set -l width (tput cols)
    set -l grn (set_color green)
    set -l mag (set_color magenta)
    set -l blu (set_color blue)
    set -l ylw (set_color yellow)
    set -l dim (set_color 8a8a8a)
    set -l rst (set_color normal)

    jq -r --arg grn "$grn" --arg mag "$mag" --arg blu "$blu" --arg ylw "$ylw" --arg dim "$dim" --arg rst "$rst" --arg width "$width" '
        reduce (.[] | .manager | length) as $x (0; if $x > . then $x else . end) as $mw |
        reduce (.[] | .package | length) as $x (0; if $x > . then $x else . end) as $pw |
        reduce (.[] | .version | length) as $x (0; if $x > . then $x else . end) as $vw |
        ($mw + $pw + $vw + 8) as $prefix_len |
        (($width | tonumber) - $prefix_len) as $desc_width |
        . as $data |
        range(length) |
        . as $i |
        $data[$i] |
        .manager as $m |
        (if $m == "brew" then $grn elif $m == "uv" then $mag elif $m == "bun" then $blu else $ylw end) as $c |
        (if $i % 2 == 1 then $dim else "" end) as $row |
        ($row + "  " + $c + ($m + " " * ($mw - ($m | length))) + $rst + $row + "  " + (.package | . + " " * ($pw - length)) + "  " + (.version | . + " " * ($vw - length)) + "  ") as $prefix |
        (" " * $prefix_len) as $indent |
        .description as $desc |
        if $desc_width < 10 or ($desc | length) <= $desc_width then
            $prefix + $desc + $rst
        else
            ($desc | split(" ") | map(select(length > 0))) as $words |
            reduce $words[] as $word ([{line: "", first: true}];
                if .[-1].line == "" then
                    .[:-1] + [.[-1] + {line: $word}]
                elif (.[-1].line | length) + 1 + ($word | length) <= $desc_width then
                    .[:-1] + [.[-1] + {line: (.[-1].line + " " + $word)}]
                else
                    . + [{line: $word, first: false}]
                end
            ) |
            map(
                if .first then
                    $prefix + .line + $rst
                else
                    $row + $indent + .line + $rst
                end
            ) | join("\n")
        end
    ' $json_file
end

function __tools_pkg_json_read --description 'Read version and description from a package.json file'
    if not test -f $argv[1]
        echo '{}'
        return
    end
    jq -c '{version: (.version // ""), description: (.description // "")}' $argv[1] 2>/dev/null
end

function __tools_uv_metadata_read --description 'Read version and description from a Python METADATA file'
    if not test -f $argv[1]
        echo '{}'
        return
    end
    set -l ver (grep -m1 '^Version:' $argv[1] 2>/dev/null | string replace -r '^Version:\s*' '')
    set -l desc (grep -m1 '^Summary:' $argv[1] 2>/dev/null | string replace -r '^Summary:\s*' '')
    jq -n --arg v "$ver" --arg d "$desc" '{version: $v, description: $d}'
end

function __tools_uv_dist_info --description 'Find dist-info directory for a uv tool by name'
    set -l tool $argv[1]
    set -l tool_norm (echo $tool | string replace -a '-' '_')
    set -l lib_dir ~/.local/share/uv/tools/$tool/lib
    set -l match ""
    for d in (find $lib_dir -maxdepth 3 -name "*.dist-info" -type d 2>/dev/null)
        set -l name (grep -m1 '^Name:' $d/METADATA 2>/dev/null | string replace -r '^Name:\s*' '')
        set -l name_norm (echo $name | string replace -a '-' '_')
        if test "$name_norm" = "$tool_norm"
            set match $d
            break
        end
    end
    echo $match
end

function __tools_brew_list --description 'List brew primary global packages as JSON'
    set -l brew_info (brew leaves 2>/dev/null | xargs brew info --json=v2 2>/dev/null)
    if test -z "$brew_info"
        echo '[]'
        return
    end
    echo $brew_info | jq '[(.formulae + .casks)[] | {manager: "brew", package: .name, version: (.versions.stable // .version // ""), description: (.desc // "")}]'
end

function __tools_uv_list --description 'List uv primary global tools as JSON'
    set -l tools (ls ~/.local/share/uv/tools/ 2>/dev/null)
    set -l json "[]"
    for tool in $tools
        set -l dist_info (__tools_uv_dist_info $tool)
        set -l meta_json (__tools_uv_metadata_read $dist_info/METADATA)
        set json (echo $json | jq --arg t "$tool" --argjson m "$meta_json" '. + [{manager: "uv", package: $t, version: $m.version, description: $m.description}]')
    end
    echo $json
end

function __tools_bun_list --description 'List bun primary global packages as JSON'
    set -l root ~/.bun/install/global/node_modules
    set -l json "[]"
    for pkg in (bun pm ls -g 2>/dev/null | grep '^[├└]──' | string replace -r '^[├└]── ' '' | string replace -r '@[\d.]+$' '')
        set -l info_json (__tools_pkg_json_read $root/$pkg/package.json)
        set json (echo $json | jq --arg p "$pkg" --argjson i "$info_json" '. + [{manager: "bun", package: $p, version: $i.version, description: $i.description}]')
    end
    echo $json
end

function __tools_npm_list --description 'List npm primary global packages as JSON'
    set -l root (npm root -g 2>/dev/null)
    set -l json "[]"
    for path in (npm list -g --depth=0 --parseable 2>/dev/null)
        if not string match -q "$root/*" $path
            continue
        end
        set -l rel (string replace "$root/" '' $path)
        if test -z "$rel" -o "$rel" = "npm"
            continue
        end
        set -l info_json (__tools_pkg_json_read $root/$rel/package.json)
        set json (echo $json | jq --arg p "$rel" --argjson i "$info_json" '. + [{manager: "npm", package: $p, version: $i.version, description: $i.description}]')
    end
    echo $json
end