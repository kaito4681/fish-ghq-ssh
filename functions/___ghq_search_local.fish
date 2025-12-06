function __ghq_search_local -d "Search local ghq repositories"
    ghq list --full-path | sed 's|^|local:|'
end