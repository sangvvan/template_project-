# Specialty Food iOS App — Agent Team

You type a command. Skill-aware agents handle everything. You read the result.

---

## Setup (one time)

```bash
npm install -g @anthropic-ai/claude-code
brew install gh && gh auth login
python3 -m venv .venv && source .venv/bin/activate && pip install openai
chmod +x scripts/*.sh
```

---

## All commands

```bash
./run.sh /feature  "Add search bar to product catalog"
./run.sh /fix      "Cart total wrong when quantity changes"
./run.sh /req      "Search must support Vietnamese characters"
./run.sh /test     US-003
./run.sh /test     all
./run.sh /review   12
./run.sh /review   12 merge
./run.sh /skill    embedded/can-bus "CAN bus communication patterns"
./run.sh /status
./run.sh /retro
./run.sh /release  v1.0.0
./run.sh /help
```

---

## Agent team structure

```
.agent/
├── config/
│   └── agent.config          ← PROJECT_TYPE, INTERACTIVE, AUTO_MERGE...
├── agents/
│   ├── ba.md                 ← BA Agent identity + checklist
│   ├── architect.md          ← Architect Agent + LLM routing rules
│   ├── ios.md                ← iOS Agent conventions
│   ├── backend.md            ← Backend Agent conventions
│   ├── qa.md                 ← QA Agent test patterns
│   ├── devops.md             ← DevOps Agent PR/release patterns
│   └── review.md             ← Review Agent quality gate
└── skills/
    ├── core/                 ← git, traceability, pr (always loaded)
    ├── ios/                  ← swiftui, payment
    ├── backend/              ← fastapi, postgres
    ├── embedded/             ← c-conventions, rtos, hardware-qa
    ├── qa/                   ← (add your QA patterns)
    └── devops/               ← (add your DevOps patterns)
```

---

## Add a custom skill

```bash
# Create skill file with template
./run.sh /skill embedded/can-bus "CAN bus communication patterns"

# Edit the generated file
open .agent/skills/embedded/can-bus.md

# Register it in scripts/load-skills.sh under the correct role
```

Agents automatically load skills matching PROJECT_TYPE on every run.

---

## Switch project type

Edit `.agent/config/agent.config`:

```bash
PROJECT_TYPE=ios+backend    # this project (default)
PROJECT_TYPE=embedded       # firmware project
PROJECT_TYPE=backend        # API-only project
```

---

## Interactive vs automatic

```bash
# .agent/config/agent.config
INTERACTIVE=false   # default — fully automatic
INTERACTIVE=true    # agents pause after each phase
```

Or override per-command:
```bash
./run.sh /feature "search bar" --interactive
./run.sh /feature "search bar" --no-interactive
```
