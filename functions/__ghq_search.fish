function __ghq_search -d 'Search ghq repositories (local and remote)'
    funcsave __ghq_search_local __ghq_search_remote >/dev/null 2>&1

    set -l to_local "change-prompt([Local] > )+change-header(CTRL-R: Switch Mode to Remote SSH)+reload(fish -c '__ghq_search_local')"
    set -l to_remote "change-prompt([Remote] > )+change-header(CTRL-R: Switch Mode to Local)+reload(fish -c '__ghq_search_remote')"

    set -l toggle_cmd "transform:echo {fzf:prompt} | grep -q 'Local' && echo '$to_remote' || echo '$to_local'"

	# exec fzf
    set -l result ( \
        __ghq_search_local | fzf \
            --ansi \
            --delimiter : \
            --with-nth 2.. \
            --prompt="[Local] > " \
            --header="CTRL-R: Switch Mode to Remote SSH" \
            --bind "ctrl-r:$toggle_cmd" \
    )

	# process the results
    if test -n "$result"
        set -l type (string split -m 2 ":" -- $result)[1]

        if test "$type" = "local"
            set -l path (string split -m 1 ":" -- $result)[2]
            cd "$path"
        
        else if test "$type" = "remote"
            set -l host (string split -m 2 ":" -- $result)[2]
            set -l path (string split -m 2 ":" -- $result)[3]
            
            echo "Connecting to $host..."
            ssh -t "$host" "cd '$path' && exec \$SHELL -l"
            
        else if test "$type" = "error"
             echo "Error: GHQ_REMOTE_HOSTS is not set."
        end
    end

    commandline -f repaint
end
