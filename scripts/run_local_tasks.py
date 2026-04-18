#!/usr/bin/env python3
"""
scripts/run_local_tasks.py

Batch runner for tasks with llm_execution.target = local.
Calls LM Studio (Gemma 4) via OpenAI-compatible API.

Setup:
  pip install openai
  Open LM Studio → load Gemma 4 → Start Server (default: localhost:1234)

Usage:
  python scripts/run_local_tasks.py
"""

import os
import re
import glob
from datetime import date
from openai import OpenAI

LM_STUDIO_URL = "http://localhost:1234/v1"
MODEL_ID       = "google/gemma-4-e4b"
TASKS_DIR      = "docs/tasks"
OUTPUT_DIR     = "output/local"

SYSTEM_PROMPT = """You are a professional AI coding assistant.
Your job: implement exactly what is specified in the task provided.

Mandatory conventions:
- Python: type hints required, Pydantic v2, async def for endpoints, no print()
- Swift: MVVM, @StateObject / @ObservedObject used correctly, no hardcoded colors or fonts
- Output code only — no lengthy explanations unless the task explicitly asks for them
- Put the file path as a comment at the top of every code file

Example:
# app/schemas/product.py
[code here]
"""

client = OpenAI(
    base_url=LM_STUDIO_URL,
    api_key="lm-studio"
)


def parse_task(filepath: str) -> dict:
    with open(filepath, "r") as f:
        content = f.read()

    meta = {}
    for field in ["id", "target", "assigned_to", "complexity", "status"]:
        m = re.search(rf"{field}\s*:\s*(.+)", content)
        if m:
            meta[field] = m.group(1).strip()

    meta["content"] = content
    meta["filepath"] = filepath
    return meta


def get_local_tasks() -> list[dict]:
    tasks = []
    for fp in sorted(glob.glob(f"{TASKS_DIR}/TASK-*.md")):
        task = parse_task(fp)
        if (task.get("target") == "local"
                and task.get("status") == "todo"):
            tasks.append(task)

    complexity_order = {"low": 0, "medium": 1, "high": 2}
    tasks.sort(key=lambda t: complexity_order.get(t.get("complexity", "high"), 2))
    return tasks


def run_task(task: dict) -> str:
    print(f"  Running {task['id']} (complexity: {task.get('complexity', '?')})...")
    response = client.chat.completions.create(
        model=MODEL_ID,
        messages=[
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user",   "content": task["content"]}
        ],
        temperature=0.15,
        max_tokens=2048,
        stream=False
    )
    return response.choices[0].message.content


def save_output(task: dict, result: str):
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    out_path = f"{OUTPUT_DIR}/{task['id']}_output.md"
    with open(out_path, "w") as f:
        f.write(f"# Output: {task['id']}\n")
        f.write(f"generated_at : {date.today()}\n")
        f.write(f"model        : {MODEL_ID}\n\n")
        f.write(result)
    print(f"  Saved → {out_path}")


def mark_done(task: dict):
    with open(task["filepath"], "r") as f:
        content = f.read()

    content = content.replace(
        "status      : todo",
        f"status      : done\n"
        f"completed_at : {date.today()}\n"
        f"completed_by : local/{MODEL_ID}"
    )

    with open(task["filepath"], "w") as f:
        f.write(content)


def main():
    print("=" * 50)
    print("LM Studio Local Task Runner")
    print(f"Model    : {MODEL_ID}")
    print(f"Endpoint : {LM_STUDIO_URL}")
    print("=" * 50)
    print()

    tasks = get_local_tasks()
    if not tasks:
        print("No local tasks with status: todo found.")
        return

    print(f"Found {len(tasks)} task(s) (sorted low → high complexity):\n")
    for t in tasks:
        print(f"  {t['id']:12}  [{t.get('complexity', '?'):6}]  {t.get('assigned_to', '')}")

    print()
    confirm = input("Run all? (y/n): ").strip().lower()
    if confirm != "y":
        print("Aborted.")
        return

    print()
    for task in tasks:
        result = run_task(task)
        save_output(task, result)
        mark_done(task)

    print()
    print(f"Done. {len(tasks)} task(s) completed.")
    print(f"Output saved to: {OUTPUT_DIR}/")
    print()
    print("Next step: review output with Claude Code before merging.")
    print('  "Read CLAUDE.md and all files in output/local/.')
    print('   Review each output against conventions and fix any issues."')


if __name__ == "__main__":
    main()
