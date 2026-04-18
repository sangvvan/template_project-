#!/usr/bin/env bash
# scripts/orchestrate.sh
# Full autonomous SDLC pipeline with skill-aware agents.
# Usage: ./scripts/orchestrate.sh "Feature description"

set -e
FEATURE="${1:-}"
[ -z "$FEATURE" ] && echo "Usage: ./scripts/orchestrate.sh \"feature\"" && exit 1

# ── Load config ────────────────────────────────────────────────
source .agent/config/agent.config
source .agent/config/agent.config
source scripts/load-skills.sh

# ── CLI flag overrides ─────────────────────────────────────────
for arg in "$@"; do
  case $arg in
    --interactive)    INTERACTIVE=true  ;;
    --no-interactive) INTERACTIVE=false ;;
    --auto-merge)     AUTO_MERGE=true   ;;
    --skip-local)     LOCAL_LLM=false   ;;
  esac
done

# ── Setup ──────────────────────────────────────────────────────
DATE=$(date +%Y-%m-%d)
BRANCH="feature/$(echo "$FEATURE" | tr '[:upper:]' '[:lower:]' | sed 's/ /-/g' | cut -c1-50)"
REPORT_FILE="output/reports/${DATE}-$(echo "$FEATURE" | tr '[:upper:]' '[:lower:]' | sed 's/ /-/g' | cut -c1-30).md"
mkdir -p output/reports

if [ "$INTERACTIVE" = "true" ]; then
  CLAUDE_FLAGS="--print"
  CLAUDE_IMPL_FLAGS=""
else
  CLAUDE_FLAGS="--print --dangerously-skip-permissions"
  CLAUDE_IMPL_FLAGS="--print --dangerously-skip-permissions"
fi

# ── Helpers ────────────────────────────────────────────────────
BLUE='\033[0;34m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
phase_header() { echo -e "\n${BLUE}══ Phase $1: $2 ══${NC}"; }
phase_pause() {
  [ "$INTERACTIVE" = "true" ] && {
    echo -e "\n${YELLOW}Phase $1 done. Press ENTER to continue or Ctrl+C to stop.${NC}"
    read -r
  }
}
should_skip() { echo "$SKIP_PHASES" | tr ',' '\n' | grep -q "^${1}$"; }
append() { echo "$1" >> "$REPORT_FILE"; }

# ── Init report ────────────────────────────────────────────────
cat > "$REPORT_FILE" << HEADER
# Feature Report: $FEATURE
Date         : $DATE
Branch       : $BRANCH
Project type : $PROJECT_TYPE
Mode         : $([ "$INTERACTIVE" = "true" ] && echo "Interactive" || echo "Automatic")
HEADER

echo ""
echo -e "${BLUE}  Agent Team — Starting${NC}"
echo "  Feature      : $FEATURE"
echo "  Project type : $PROJECT_TYPE"
echo "  Mode         : $([ "$INTERACTIVE" = "true" ] && echo 'Interactive' || echo 'Automatic')"
echo "  Skills from  : .agent/skills/"
echo ""

# ══════════════════════════════════════════════════════════════
# PHASE 1 — BA Agent
# ══════════════════════════════════════════════════════════════
if ! should_skip 1; then
  phase_header "1" "BA Agent — Requirements + User Stories"

  BA_PROMPT=$(build_prompt "ba" "
Feature: \"$FEATURE\"
Date: $DATE
$([ "$INTERACTIVE" = "false" ] && echo "Do not ask questions. Document all assumptions in the REQ file.")

1. Find next REQ number (check docs/requirements/).
2. Create docs/requirements/REQ-{n}.md — use REQ-001.md as template.
3. Create all User Stories in docs/user-stories/US-{n}.md.
4. Update docs/traceability.md.

Self-review using your checklist before finishing.
Output your ## BA Summary block at the end.")

  OUT=$(claude $CLAUDE_FLAGS "$BA_PROMPT" --allowedTools "Read,Write,Edit,MultiEdit,Glob,Grep")
  echo "$OUT"
  append "## Phase 1 — Requirements & User Stories"
  append "$OUT"
  append ""
  phase_pause 1 2
fi

# ══════════════════════════════════════════════════════════════
# PHASE 2 — Architect Agent
# ══════════════════════════════════════════════════════════════
if ! should_skip 2; then
  phase_header "2" "Architect Agent — Tasks + LLM Routing"

  ARCH_PROMPT=$(build_prompt "architect" "
Feature: \"$FEATURE\"
Date: $DATE
Project type: $PROJECT_TYPE
Local model: $LOCAL_MODEL | Cloud model: $CLOUD_MODEL
$([ "$INTERACTIVE" = "false" ] && echo "Do not ask which task to start with. Decide order autonomously. Backend tasks first, then client, then QA.")

1. Design DB schema changes if needed — docs/decisions/ADR-{n}.md.
2. Find next TASK numbers (check docs/tasks/).
3. Create TASK-{n}.md for every unit of work.
4. Fill llm_execution for every task using your routing rules.
5. Update docs/traceability.md.

Self-review using your checklist before finishing.
Output your ## Architect Summary block at the end.")

  OUT=$(claude $CLAUDE_FLAGS "$ARCH_PROMPT" --allowedTools "Read,Write,Edit,MultiEdit,Glob,Grep")
  echo "$OUT"
  append "## Phase 2 — Architecture & Tasks"
  append "$OUT"
  append ""
  phase_pause 2 3
fi

# ══════════════════════════════════════════════════════════════
# PHASE 3 — Local LLM (LM Studio)
# ══════════════════════════════════════════════════════════════
if ! should_skip 3 && [ "$LOCAL_LLM" = "true" ]; then
  phase_header "3" "Local Agent — LM Studio ($LOCAL_MODEL)"

  if curl -s $LOCAL_ENDPOINT/models > /dev/null 2>&1; then
    source .venv/bin/activate 2>/dev/null || true
    LOCAL_OUT=$(python scripts/run_local_tasks.py 2>&1)
    echo "$LOCAL_OUT"

    # Review Agent checks local output
    REVIEW_PROMPT=$(build_prompt "review" "
Phase 3 just completed: LM Studio ($LOCAL_MODEL) ran local tasks for: \"$FEATURE\"
Date: $DATE

Read all files in output/local/ created today.
Check against conventions in the loaded skills.
Fix violations inline. Do not ask — fix and move on.
Output your ## Phase 3 Review block.")

    REV=$(claude $CLAUDE_FLAGS "$REVIEW_PROMPT" --allowedTools "Read,Write,Edit,MultiEdit,Glob")
    echo "$REV"
    append "## Phase 3 — Local Tasks"
    append "$LOCAL_OUT"
    append "$REV"
  else
    echo "  LM Studio not running — skipping local tasks."
    append "## Phase 3 — Local Tasks: Skipped (LM Studio not running)"
  fi
  append ""
  phase_pause 3 4
else
  should_skip 3 && echo "  Phase 3: Skipped"
  [ "$LOCAL_LLM" = "false" ] && echo "  Phase 3: Skipped (LOCAL_LLM=false)"
fi

# ══════════════════════════════════════════════════════════════
# PHASE 4 — Implementation (Cloud tasks)
# ══════════════════════════════════════════════════════════════
if ! should_skip 4; then
  phase_header "4" "Implementation — Cloud tasks ($CLOUD_MODEL)"

  git checkout -b "$BRANCH" 2>/dev/null || git checkout "$BRANCH"
  git add docs/ output/ 2>/dev/null || true
  git commit -m "docs: scaffold for '$FEATURE'" --allow-empty

  # Determine agent roles based on project type
  AGENT_ROLES="iOS Agent and Backend Agent"
  echo "$PROJECT_TYPE" | grep -q "embedded" && AGENT_ROLES="$AGENT_ROLES and Embedded Agent"

  IMPL_PROMPT=$(build_prompt "ios" "
You are acting as: $AGENT_ROLES
Feature: \"$FEATURE\"
Date: $DATE
$([ "$INTERACTIVE" = "false" ] && echo "Do not ask for confirmation. Implement all cloud tasks sequentially without pausing.")

Read all TASK files where target=cloud AND status=todo for this feature.
Implement each task as the correct agent role.
After each task: update status→done, completed_at→$DATE, commit with format from core/git skill.

Then act as Review Agent:
Check your own output against all loaded skills. Fix violations. Commit fixes.
Update docs/traceability.md.

Output your ## iOS Summary / ## Backend Summary and ## Phase 4 Review blocks.")

  OUT=$(claude $CLAUDE_IMPL_FLAGS "$IMPL_PROMPT" --allowedTools "Read,Write,Edit,MultiEdit,Bash,Glob,Grep")
  echo "$OUT"
  append "## Phase 4 — Implementation"
  append "$OUT"
  append ""
  phase_pause 4 5
fi

# ══════════════════════════════════════════════════════════════
# PHASE 5 — QA Agent
# ══════════════════════════════════════════════════════════════
if ! should_skip 5; then
  phase_header "5" "QA Agent — Tests"

  QA_PROMPT=$(build_prompt "qa" "
Feature: \"$FEATURE\"
Date: $DATE
Project type: $PROJECT_TYPE
$([ "$INTERACTIVE" = "false" ] && echo "Do not ask which tests to run. Run everything autonomously.")

1. Create docs/qa/{US-id}-test-plan.md for each US in this feature.
2. Run tests if infrastructure exists:
   Backend: cd backend && python -m pytest --tb=short 2>&1 | tail -30
   iOS: xcodebuild test 2>&1 | tail -30
3. Fix failing tests. Re-run to confirm.
4. Update docs/traceability.md.

Self-review using your checklist before finishing.
Output your ## QA Summary block.")

  OUT=$(claude $CLAUDE_FLAGS "$QA_PROMPT" --allowedTools "Read,Write,Edit,MultiEdit,Bash,Glob,Grep")
  echo "$OUT"
  append "## Phase 5 — QA"
  append "$OUT"
  append ""
  phase_pause 5 6
fi

# ══════════════════════════════════════════════════════════════
# PHASE 6 — DevOps: Push + PR
# ══════════════════════════════════════════════════════════════
if ! should_skip 6; then
  phase_header "6" "DevOps — Push + GitHub PR"

  git add -A
  git commit -m "feat: complete '$FEATURE'" --allow-empty
  git push -u origin "$BRANCH"

  DEVOPS_PROMPT=$(build_prompt "devops" "
Feature: \"$FEATURE\"
Branch: $BRANCH
Date: $DATE
Report file: $REPORT_FILE

Read docs/traceability.md and $REPORT_FILE.
Generate a GitHub PR body following the pr skill format.
Include LLM routing stats: how many tasks ran on $LOCAL_MODEL vs $CLOUD_MODEL.

Output only the PR body markdown — nothing else.")

  PR_BODY=$(claude $CLAUDE_FLAGS "$DEVOPS_PROMPT" --allowedTools "Read,Glob")

  gh pr create \
    --title "feat: $FEATURE" \
    --body "$PR_BODY" \
    --base develop \
    --label "ai-generated"

  PR_URL=$(gh pr view --json url -q .url 2>/dev/null || echo "check GitHub")
  append "## Phase 6 — Pull Request"
  append "PR: $PR_URL"

  [ "$AUTO_MERGE" = "true" ] && gh pr merge --squash --delete-branch && echo -e "${GREEN}  Auto-merged.${NC}"
fi

# ── Final ──────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}══════════════════════════════════════════${NC}"
echo -e "${GREEN}  All phases complete.${NC}"
echo -e "${GREEN}══════════════════════════════════════════${NC}"
echo "  Report : $REPORT_FILE"
echo "  PR     : ${PR_URL:-skipped}"
echo ""
[ "$INTERACTIVE" = "false" ] && echo "  → ./run.sh /review <PR-number> merge"
echo ""
