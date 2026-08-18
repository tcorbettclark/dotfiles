function load-dot-env
    if test -f $argv[1]
        for line in (cat $argv[1] | string match -r -v '^#|^\\s*$')
            set -l item (string split -m 1 '=' $line)
            set -gx $item[1] (string trim -c '"\'' $item[2])
        end
        echo "Loaded environment variables from $argv[1]"
    else
        echo "File not found: $argv[1]"
    end
end
