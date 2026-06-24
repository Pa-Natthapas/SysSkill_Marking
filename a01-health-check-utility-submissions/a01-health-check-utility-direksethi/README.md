[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/cE3X-73h)
# ICCS121 A1 — System Health Check Script

> Mini Project — Module 1 (after L06)
> Weight: 10% of final grade
> Submitted via **GitHub Classroom**

---

## What this assignment is

Build `health_check.sh` — a bash script that inspects your own machine and prints a six-section health report — plus `A1_report.md` explaining every command and conditional you wrote.

Full spec: see [`A1-health-check-script.md`](A1-health-check-script.md).

---

## Repository layout (what you must submit)

```
.
├── health_check.sh    ← your script (executable, bash)
├── A1_report.md       ← your writeup (Markdown, four sections)
└── README.md          ← this file (or replace with your own short note)
```

Do **not** commit:
- `node_modules/`, `__pycache__/`, IDE folders (`.vscode/`, `.idea/`)
- Personal data accidentally captured in script output (redact before committing if you paste sample output)
- Compiled binaries, archives, screenshots — none are required

---

## Platform

Pick **one**: macOS **or** Linux (Linux VM is fine if you are on Windows). Declare your platform at the top of `A1_report.md`. The grader runs your script on the platform you declared. See the "Platform — Pick One" section of the full spec.

---

## How to work on it

```bash
# 1. Clone the GitHub Classroom repo created for you
git clone <your-classroom-repo-url>
cd <your-classroom-repo>

# 2. Write your script
chmod +x health_check.sh
./health_check.sh                # run it; iterate until output matches the spec

# 3. Sanity-check syntax before you commit
bash -n health_check.sh          # silent = OK

# 4. Commit and push as you go (small commits beat one giant final push)
git add health_check.sh A1_report.md
git commit -m "Section 3 memory health working"
git push
```

Your **last push before the deadline** is what gets graded. Push early, push often — late pushes after the deadline are ignored.

---

## Academic Integrity (read this)

- Write the code **yourself**. No ChatGPT, Claude, Copilot, Cursor, Gemini, or any AI tool.
- Discussing the *approach* with a classmate is fine. Sharing code is not.
- The instructor may do a 2-minute oral spot-check on your script. If you wrote it, this is easy.

Full rules: see "Academic Integrity" in [`A1-health-check-script.md`](A1-health-check-script.md).

---

## Submission Checklist

- [ ] `health_check.sh` runs without errors on my declared platform
- [ ] `bash -n health_check.sh` is silent (syntax OK)
- [ ] All 6 sections appear in the output
- [ ] `[WARNING]` lines appear only on warnings
- [ ] `A1_report.md` has Sections A, B, C, D — and declares the platform at the top
- [ ] Section B has ≥ 10 rows
- [ ] Section C covers every `if` block in the script
- [ ] Last commit is **before** the deadline shown on GitHub Classroom

---

## Getting help

- Course Discord — tag `@SyskillsTA` for clarification questions (not for "is my code right")
- `man <command>` — your first stop for any flag or option you're unsure about

Good luck. Keep the script after the term — it's a real tool.
