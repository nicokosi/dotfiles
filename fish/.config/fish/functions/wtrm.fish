function wtrm --description 'Supprimer des worktrees choisis avec gum'
    # Tab separates label from value: commit subjects contain ':'
    set -l choix (command wt list --format json \
        | jq -r '.items[] | select(.worktree and (.worktree.main|not))
                 | "\(.branch // .worktree.path) — \(.head.subject)\t\(.branch // .worktree.path)"' \
        | gum choose --no-limit --header 'Worktrees à supprimer (espace pour cocher)' \
                     --label-delimiter=\t)
    test (count $choix) -eq 0; and return
    printf '  %s\n' $choix
    gum confirm "Supprimer ces "(count $choix)" worktree(s) ?"; and wt remove $argv $choix
end
