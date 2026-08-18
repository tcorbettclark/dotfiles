function wtn --wraps='wt switch -- create' --wraps='wt switch --create' --description 'alias wtn=wt switch --create'
    wt switch --create $argv
end
