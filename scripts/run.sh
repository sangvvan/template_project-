#!/usr/bin/env bash
# scripts/run.sh — Command palette for the agent team
#
# Usage:
#   ./run.sh /feature "Add search bar to product catalog"
#   ./run.sh /fix "Cart total wrong when quantity changes"
#   ./run.sh /test US-003
#   ./run.sh /review 12
#   ./run.sh /review 12 merge
#   ./run.sh /req "Search must support Vietnamese text"
#   ./run.sh /status
#   ./run.sh /retro
#   ./run.sh /release v1.0.0

set -e

# ── Load config + skills ───────────────────────────────────────
source .agent/config/agent.config 2>/dev/null || true
source scripts/load-skills.sh 2>/dev/null || true
DATE=$(date +%Y-%m-%d)
CMD="${1:-}"
ARG1="${2:-}"
ARG2="${3:-}"

# ── Color output ───────────────────────────────────────────────
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

header() { echo -e "\n${BLUE}▶ $1${NC}\n"; }
done_msg() { echo -e "\n${GREEN}✓ $1${NC}\n"; }
warn() { echo -e "\n${YELLOW}⚠ $1${NC}\n"; }

# ── Help ───────────────────────────────────────────────────────
if [ -z "$CMD" ] || [ "$CMD" = "/help" ]; then
  echo ""
  echo "  Agent Team — Command Palette"
  echo "  ──────────────────────────────────────────────"
  echo "  /feature  \"description\"        Run full SDLC pipeline for a new feature"
  echo "  /fix      \"bug description\"    Quick fix — skip BA/Architect phases"
  echo "  /req      \"new requirement\"    Add requirement to existing feature"
  echo "  /test     [US-id|all]          Run tests for a US or everything"
  echo "  /review   <PR-number> [merge]  Review a PR, optionally auto-merge"
  echo "  /status                        Show tasks, PRs, coverage at a glance"
  echo "  /retro                         Generate sprint retrospective report"
  echo "  /release  <version>            Tag release + generate release notes"
  echo "  ──────────────────────────────────────────────"
  echo ""
  exit 0
fi

# ══════════════════════════════════════════════════════════════
# /feature — Full SDLC pipeline
# ══════════════════════════════════════════════════════════════
if [ "$CMD" = "/feature" ]; then
  [ -z "$ARG1" ] && echo "Usage: ./run.sh /feature \"description\"" && exit 1
  header "/feature: $ARG1"
  ./scripts/orchestrate.sh "$ARG1"
  done_msg "Feature pipeline complete. Check the PR."

# ══════════════════════════════════════════════════════════════
# /fix — Quick bug fix, no SDLC phases
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/fix" ]; then
  [ -z "$ARG1" ] && echo "Usage: ./run.sh /fix \"bug description\"" && exit 1
  header "/fix: $ARG1"

  BRANCH="fix/$(echo "$ARG1" | tr '[:upper:]' '[:lower:]' | sed 's/ /-/g' | cut -c1-40)"
  git checkout -b "$BRANCH" 2>/dev/null || git checkout "$BRANCH"

  claude --print --dangerously-skip-permissions \
    "Read CLAUDE.md.
     You are the iOS Agent and Backend Agent combined.

     Bug: \"$ARG1\"
     Date: $DATE

     Steps:
     1. Find the root cause — search relevant source files.
     2. Fix with minimal change. Do not refactor unrelated code.
     3. Add or update a unit test that catches this exact bug.
     4. Commit: fix: $ARG1

     Then act as the Review Agent:
     Check your own fix for: correctness, no regressions, conventions followed.
     If issues found, fix them before finishing.

     Final output (no fluff):
     ## Fix Summary
     Root cause: ...
     Files changed: ...
     Test added: ...
     Review: PASSED | FIXED (list what you corrected)" \
    --allowedTools "Read,Write,Edit,MultiEdit,Bash,Glob,Grep"

  git push -u origin "$BRANCH"

  gh pr create \
    --title "fix: $ARG1" \
    --body "**Bug**: $ARG1
**Date**: $DATE
**Type**: Hotfix — targeted change only

Checklist:
- [ ] Root cause identified
- [ ] Minimal fix applied
- [ ] Unit test added
- [ ] No regressions" \
    --base develop \
    --label "bugfix,ai-generated"

  done_msg "Fix PR opened. Review and merge."

# ══════════════════════════════════════════════════════════════
# /req — Add a new or updated requirement
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/req" ]; then
  [ -z "$ARG1" ] && echo "Usage: ./run.sh /req \"new requirement text\"" && exit 1
  header "/req: $ARG1"

  claude --print --dangerously-skip-permissions \
    "Read CLAUDE.md and all files in docs/requirements/.
     You are the BA Agent.

     New requirement request: \"$ARG1\"
     Date: $DATE

     Steps:
     1. Check if this extends an existing REQ or is brand new.
        - If extends: create REQ-{id}-v2.md that supersedes the old one.
        - If new: create REQ-{n}.md with next available number.
     2. Create or update User Stories in docs/user-stories/ if needed.
     3. Update docs/traceability.md.

     Then act as the Review Agent:
     Check: all fields complete, change_reason filled, supersedes correct.
     Fix any issues.

     Final output:
     ## Requirement Summary
     Action: created NEW REQ-{n} | created REQ-{id}-v2 superseding REQ-{id}
     Files created: ...
     User Stories affected: ...
     Next step: run ./run.sh /feature \"$ARG1\" to implement" \
    --allowedTools "Read,Write,Edit,MultiEdit,Glob,Grep"

  done_msg "Requirement documented. Run /feature to implement it."

# ══════════════════════════════════════════════════════════════
# /test — Run tests for a specific US or all
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/test" ]; then
  TARGET="${ARG1:-all}"
  header "/test: $TARGET"

  claude --print --dangerously-skip-permissions \
    "Read CLAUDE.md.
     You are the QA Agent.
     Target: $TARGET
     Date: $DATE

     Steps:
     1. If target is a US-id (e.g. US-003):
        - Read docs/user-stories/$TARGET.md and its test plan in docs/qa/.
        - Run tests related to that US only.
     2. If target is 'all':
        - Run all available tests.

     Run commands:
       Backend : cd backend && python -m pytest --tb=short -v 2>&1 | tail -40
       iOS     : xcodebuild test -scheme AppName 2>&1 | tail -40

     If any test fails:
       - Fix the implementation (not the test, unless the test is wrong).
       - Re-run to confirm passing.
       - Commit fix: test: fix failing tests for $TARGET

     Final output:
     ## Test Report — $TARGET
     | Test | Result | Notes |
     Summary: X passed / Y failed / Z skipped
     Action taken: (what was fixed, or 'none')" \
    --allowedTools "Read,Write,Edit,MultiEdit,Bash,Glob,Grep"

  done_msg "Tests complete."

# ══════════════════════════════════════════════════════════════
# /review — Review a GitHub PR
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/review" ]; then
  [ -z "$ARG1" ] && echo "Usage: ./run.sh /review <PR-number> [merge]" && exit 1
  header "/review: PR #$ARG1"

  DIFF=$(gh pr diff "$ARG1" 2>/dev/null)
  PR_TITLE=$(gh pr view "$ARG1" --json title -q .title 2>/dev/null)
  PR_BODY=$(gh pr view "$ARG1" --json body -q .body 2>/dev/null)

  REVIEW=$(claude --print --dangerously-skip-permissions \
    "You are a senior engineer reviewing a pull request.

     PR #$ARG1: $PR_TITLE

     PR Description:
     $PR_BODY

     Diff:
     $DIFF

     Review criteria (from CLAUDE.md):
     1. Conventions: type hints, Pydantic v2, no hardcoded colors/fonts
     2. Architecture: MVVM respected, logic in service layer not views
     3. Security: no sensitive data hardcoded, payment/auth correct
     4. Tests: new code has tests, acceptance criteria covered
     5. Docs: traceability updated, task status = done

     Output format (strict):
     ## PR Review — #$ARG1
     ### Verdict
     APPROVE | REQUEST CHANGES

     ### Summary
     (2 sentences max)

     ### Issues
     (file:line — description, or 'None')

     ### Suggestions
     (optional, non-blocking)" \
    --allowedTools "Read")

  echo "$REVIEW"

  if echo "$REVIEW" | grep -q "APPROVE"; then
    if [ "$ARG2" = "merge" ]; then
      gh pr merge "$ARG1" --squash --delete-branch
      done_msg "PR #$ARG1 merged and branch deleted."
    else
      echo ""
      echo "  Verdict: APPROVE"
      echo "  To merge: ./run.sh /review $ARG1 merge"
    fi
  else
    warn "Changes requested. Fix issues, then run /review again."
  fi

# ══════════════════════════════════════════════════════════════
# /status — Project status at a glance
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/status" ]; then
  header "/status"

  echo "── Open PRs ────────────────────────────────"
  gh pr list --state open 2>/dev/null || echo "  None"

  echo ""
  echo "── Tasks ───────────────────────────────────"
  TODO=$(grep -rl "status      : todo" docs/tasks/ 2>/dev/null | wc -l | tr -d ' ')
  DONE=$(grep -rl "status      : done" docs/tasks/ 2>/dev/null | wc -l | tr -d ' ')
  LOCAL=$(grep -rl "target      : local" docs/tasks/ 2>/dev/null | xargs grep -l "status      : todo" 2>/dev/null | wc -l | tr -d ' ')
  CLOUD=$(grep -rl "target      : cloud" docs/tasks/ 2>/dev/null | xargs grep -l "status      : todo" 2>/dev/null | wc -l | tr -d ' ')
  echo "  Todo : $TODO  (local: $LOCAL  cloud: $CLOUD)"
  echo "  Done : $DONE"

  echo ""
  echo "── Recent reports ──────────────────────────"
  ls -t output/reports/*.md 2>/dev/null | head -5 | while read f; do
    echo "  $(basename $f)"
  done || echo "  None yet"
  echo ""

# ══════════════════════════════════════════════════════════════
# /retro — Retrospective report
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/retro" ]; then
  header "/retro"

  claude --print --dangerously-skip-permissions \
    "Read CLAUDE.md, docs/traceability.md, and all reports in output/reports/.

     You are the team lead writing a retrospective.

     Generate a retrospective report covering all recent work.

     ## Retrospective Report — $DATE

     ### What was shipped
     (list features with REQ → task count → local vs cloud breakdown)

     ### Metrics
     - Total tasks: X (local: Y, cloud: Z)
     - Token efficiency: local tasks saved approximately Y cloud calls
     - PRs merged: N

     ### Patterns observed
     - What types of tasks ran well on local LLM?
     - Any recurring issues caught by the Review Agent?
     - Any phases that consistently needed fixes?

     ### Recommendations
     - Adjustments to llm-routing-spec.md (if any patterns suggest it)
     - CLAUDE.md convention gaps discovered
     - Process improvements

     Save this report to output/reports/retro-$DATE.md" \
    --allowedTools "Read,Write,Glob"

  done_msg "Retro saved to output/reports/retro-$DATE.md"

# ══════════════════════════════════════════════════════════════
# /release — Tag and generate release notes
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/release" ]; then
  [ -z "$ARG1" ] && echo "Usage: ./run.sh /release v1.0.0" && exit 1
  VERSION="$ARG1"
  header "/release: $VERSION"

  NOTES=$(claude --print --dangerously-skip-permissions \
    "Read docs/traceability.md and all files in output/reports/.
     You are the DevOps Agent writing release notes.

     Version: $VERSION
     Date: $DATE

     Generate docs/releases/$VERSION.md:

     # Release $VERSION — $DATE

     ## What's new
     (features shipped — one line each, linked to REQ)

     ## Bug fixes
     (fixes merged since last release)

     ## Technical notes
     (DB migrations, API changes, breaking changes if any)

     ## Stats
     - Features: N
     - Tasks completed: X (local: Y, cloud: Z)
     - Tests added: N

     Save the file." \
    --allowedTools "Read,Write,Glob")

  git tag -a "$VERSION" -m "Release $VERSION"
  git push origin "$VERSION"

  echo "$NOTES"
  done_msg "Release $VERSION tagged and notes saved to docs/releases/$VERSION.md"

# ══════════════════════════════════════════════════════════════
# /skill — Create a new custom skill
# ══════════════════════════════════════════════════════════════
elif [ "$CMD" = "/skill" ]; then
  bash scripts/new-skill.sh "$ARG1" "$ARG2"

# ══════════════════════════════════════════════════════════════
# Unknown command
# ══════════════════════════════════════════════════════════════
else
  echo ""
  echo "  Unknown command: $CMD"
  echo "  Run ./run.sh /help to see all commands."
  echo ""
  exit 1
fi
