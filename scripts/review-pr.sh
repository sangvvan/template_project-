#!/usr/bin/env bash
# scripts/review-pr.sh
#
# Helps you review an open PR — Claude reads the diff and
# gives you a structured review before you approve.
#
# Usage:
#   ./scripts/review-pr.sh 12        (PR number)
#   ./scripts/review-pr.sh 12 merge  (review then auto-merge if approved)

set -e

PR_NUMBER="${1:-}"
ACTION="${2:-}"

if [ -z "$PR_NUMBER" ]; then
  echo "Usage: ./scripts/review-pr.sh <PR-number> [merge]"
  exit 1
fi

echo ""
echo "Fetching PR #$PR_NUMBER diff..."
DIFF=$(gh pr diff "$PR_NUMBER")
PR_BODY=$(gh pr view "$PR_NUMBER" --json body -q .body)
PR_TITLE=$(gh pr view "$PR_NUMBER" --json title -q .title)

echo ""
echo "Running code review..."
echo ""

REVIEW=$(claude --print \
  "You are a senior engineer doing a pull request review.

   PR Title: $PR_TITLE

   PR Description:
   $PR_BODY

   Diff:
   $DIFF

   Review against these criteria (from CLAUDE.md):
   1. Conventions: type hints, Pydantic v2, no hardcoded colors/fonts
   2. Architecture: MVVM respected, no logic in Views, services layer used
   3. Security: no sensitive data hardcoded, payment/auth handled correctly
   4. Tests: new code has tests, acceptance criteria covered
   5. Docs: traceability.md updated, task status set to done

   Output your review in this format:

   ## Summary
   (2-3 sentences on what this PR does)

   ## Verdict
   APPROVE / REQUEST CHANGES / NEEDS DISCUSSION

   ## Issues
   (list any blocking or non-blocking issues with file:line references)

   ## Suggestions
   (optional improvements, not blocking)

   Be direct. No fluff." \
  --allowedTools "Read")

echo "$REVIEW"
echo ""

if echo "$REVIEW" | grep -q "APPROVE"; then
  if [ "$ACTION" = "merge" ]; then
    echo "Auto-merging PR #$PR_NUMBER..."
    gh pr merge "$PR_NUMBER" --squash --delete-branch
    echo "Merged and branch deleted."
  else
    echo "Verdict: APPROVE"
    echo "Run with 'merge' flag to auto-merge:"
    echo "  ./scripts/review-pr.sh $PR_NUMBER merge"
  fi
else
  echo "Verdict: Changes requested. Review the issues above."
  echo "After fixes are pushed, run this script again."
fi
echo ""
