function wtp --wraps='git push origin main' --wraps='git push --follow-tags origin main' --description 'alias wtp=git push --follow-tags origin main'
    git push --follow-tags origin main $argv
end
