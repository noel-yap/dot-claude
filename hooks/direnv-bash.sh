#!/usr/bin/env bash
# PreToolUse(Bash): load the nearest .envrc through direnv, so variables it exports
# (e.g. TMPDIR) apply to the command. direnv finds the .envrc by walking up from the cwd
# and evaluates it with PWD set to that .envrc's directory.
#
# The command gets an `eval "$(direnv export bash)"` prefix instead of being wrapped in
# `direnv exec ... bash -c`, so it still runs in the same shell and `cd` carries over.
# With no .envrc (or one that is not allowed) the prefix is a no-op.
#
# DIRENV_DIFF/WATCHES/DIR are cleared for the export: Claude Code is usually started from a
# direnv-loaded shell, so direnv would consider the environment current and export nothing,
# while the sandbox has already replaced TMPDIR with its own.
set -u

command -v direnv >/dev/null 2>&1 || exit 0

jq -c '
  if (.tool_input.command // "" | test("direnv export")) then empty
  else {
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      updatedInput: (.tool_input | .command = ("eval \"$(env -u DIRENV_DIFF -u DIRENV_WATCHES -u DIRENV_DIR direnv export bash 2>/dev/null)\"\n" + .command))
    }
  }
  end'
