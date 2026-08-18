function copy-latest-pdf-download --wraps='cp (ls --sort created ~/Downloads/*.pdf | tail -1)' --description 'alias copy-latest-pdf-download cp (ls --sort created ~/Downloads/*.pdf | tail -1)'
  cp (ls --sort created ~/Downloads/*.pdf | tail -1) $argv
        
end
