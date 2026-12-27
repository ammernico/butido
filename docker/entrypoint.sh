#!/bin/sh
# Set up everything butido needs, then run it.
# With no arguments, build the git example package.
set -eu

case "${1:-}" in
    --help|-h|--version|-V)
        exec butido "$@"
        ;;
esac

mkdir -p \
    /data/releases/default \
    /data/staging \
    /data/sources \
    /data/logs

# butido expects to run from the top level of a git repository.
cd /repo
if [ ! -d .git ]; then
    git init -q
    git config user.name "butido example"
    git config user.email "butido@example.invalid"
    git add .
    git commit -qm "git example repository"
fi

# Run the database migrations (idempotent).
butido db setup

if [ "$#" -eq 0 ]; then
    set -- build git --image butido-example-git:bookworm
fi

exec butido "$@"
