function __ghq_search_remote -d "Search remote ghq repositories"
    if not set -q GHQ_REMOTE_HOSTS
        echo "error:GHQ_REMOTE_HOSTS_not_set"
        return
    end

    for host in $GHQ_REMOTE_HOSTS
        set -l ghq_path "ghq"
        set -l var_name "GHQ_PATH_$host"
        if set -q $var_name
            eval set ghq_path \$$var_name
        end

        ssh -q "$host" "$ghq_path list --full-path" 2>/dev/null | sed "s|^|remote:$host:|" &
    end
    wait
end