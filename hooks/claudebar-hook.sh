#!/bin/sh
# The hook is now a small program (claudebar-hook.swift). This only passes on calls from sessions
# that were already open when it changed.
exec "$HOME/.claude/claudebar/claudebar-hook" "$@"
