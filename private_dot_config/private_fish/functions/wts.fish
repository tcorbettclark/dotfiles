function wts --wraps='wt step sync-all-from-main' --description 'alias wts=wt sync-all-from-main'
    wt sync-all-from-main $argv
end
