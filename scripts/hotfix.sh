#!/usr/bin/env bash
# scripts/hotfix.sh
#
# Quick fix workflow — skips BA/Architect phases.
# Use for bugs, small tweaks, and urgent fixes.
#
# Usage:
#   ./scripts/hotfix.sh "Fix cart total not updating on quantity change" TASK-012

set -e

DESCRIPTION="${1:-}"
TASK_REF="${2:-}"

if [ -z "$DESCRIPTION" ]; then
  echo "Usage: ./scripts/hotfix.sh \"Bug description\" [TASK-id]"
  exit 1
fi

BRANCH="fix/$(echo "$DESCRIPTION" | tr '[:upper:]' '[:lower:]' | sed 's/ /-/g' | cut -c1-40)"
DATE=$(date +%Y-%m-%d)

echo ""
echo "=========================================="
echo "  Hotfix Agent — Starting"
echo "=========================================="
echo "  Fix    : $DESCRIPTION"
echo "  Branch : $BRANCH"
echo "=========================================="
echo ""

git checkout -b "$BRANCH" 2>/dev/null || git checkout "$BRANCH"

claude --print \
  "Read CLAUDE.md.
   You are the iOS Agent and Backend Agent combined for this hotfix.

   Bug report: \"$DESCRIPTION\"
   ${TASK_REF:+Related task: $TASK_REF}

   Do the following:
   1. Find the root cause by reading relevant source files.
   2. Fix the bug with minimal change — do not refactor unrelated code.
   3. Add or update a unit test that would have caught this bug.
   4. Commit with: fix: $DESCRIPTION
   5. Write a 3-line summary: what was wrong, what you changed, how to verify." \
  --allowedTools "Read,Write,Edit,MultiEdit,Bash,Glob,Grep"

git push -u origin "$BRANCH"

gh pr create \
  --title "fix: $DESCRIPTION" \
  --body "**Bug**: $DESCRIPTION

**Root cause**: (see commit message)
**Fix**: minimal targeted change
**Test**: unit test added/updated

cc: needs review before merge to develop" \
  --base develop \
  --label "bugfix,ai-generated"

echo ""
echo "Hotfix PR opened. Review and merge."
echo ""
