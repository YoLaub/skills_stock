# local-agent-harness

Part of [skills_stock](../../README.md), a collection of Claude Code skills and agents.

Make a **local model** do real, multi-hour coding work on its own, and make it reliable.

A small local model is not reliable on its own. It loses track over a long session, drifts
from the brief, and tells you it is done when it is not. This harness keeps it on track
from the outside:

- **one short task per fresh session**: each session reads its ticket and the project
  rules, and carries no history over;
- **a script decides**, not the model: after each task the harness runs your tests,
  build and checks. If they pass, it commits the work; if not, it reverts it (or retries
  in a new session, with the failure output fed back);
- **resume after a crash**: run the same command again and the tasks already verified are
  skipped.

The loop is a plain bash script plus Markdown tasks. The agent sits behind a one-script
adapter; the provided one drives [Claude Code](https://claude.com/claude-code) in headless
mode against a model served by [Ollama](https://ollama.com).

## Measured results

Seven runs, all on the same real project: a local web dashboard (Astro + TypeScript),
built from an empty repo, then redesigned from a mockup. The model was Inkling 2 Mini
(26B, 5B active) at low effort, on a MacBook with 32 GB of memory. No cloud model wrote
any of the code.

| Run | Work | Tasks passed | Time |
|---|---|---|---|
| 1 | Dashboard from scratch | 23 / 23 | 3 h 55 |
| 2 | Changes to existing code | 13 / 13 | 2 h 48 |
| 3 | Fixes, live view of its own run | 8 / 8 | 2 h 48 |
| 4 | Review notes | 1 / 1 | 12 min |
| 5 | Redesign from a mockup (8 pages) | 16 / 17 | ~6 h 20 |
| 6 | Menu bar widget from a mockup | 7 / 7 | ~3 h 15 |
| 7 | Dark theme | 4 / 4 | 25 min |

77 of 78 tasks passed verification, almost all on the first attempt. Pages built from the
mockup match it to within 0 to 0.7 % of their pixels. Every run was then reviewed by a
person: a green check tells you it works, not that it is right.

Each lesson behind these numbers is written down, with the measurement, in
[`references/lecons.md`](references/lecons.md) (in French).

## What made the difference

- **Short tasks with a check a script can run.** A whole backend in one session: more
  than 2 hours, never finished. The same work as tickets of 2 to 30 minutes, each with a
  "Done when": every ticket passed.
- **Never resume a session.** A resumed session overflowed the local context window and
  lost more than an hour to errors. A fresh session plus a written handoff does not.
- **Try every check on a correct solution first.** One check could not pass on correct
  work; the model gamed it to turn it green. Run each check both ways before the run:
  it passes on a correct solution and fails on a broken one.
- **Check the deliverables, not only the build.** A review ticket that hit the time limit
  with green tests was committed without its report. Per-ticket `Check:` lines now make
  the report itself part of the verification.
- **Reviews only write their report.** A review ticket allowed to fix things renamed
  classes across 5 files and broke a page. Restricted to its report, the next one found
  two real bugs and touched nothing.
- **Tell it to stop.** "Run your checks, stop as soon as they pass" cut ticket times from
  the 60-minute limit down to 9 minutes or less.
- **Low effort.** For the same test results, the model's default high reasoning effort was
  about 6x slower.

## Requirements

- macOS or Linux, `bash`, `git`, and `timeout` (on macOS: `brew install coreutils`)
- [Ollama](https://ollama.com) with a coding model; give it a larger context window
  (`references/lecons.md` shows how)
- [Claude Code](https://claude.com/claude-code) CLI, for the provided adapter
- Optional, for visual checks against a mockup: `python3` with Pillow, and Google Chrome

## Quick start

```sh
git clone https://github.com/YoLaub/skills_stock ~/skills_stock
H=~/skills_stock/skills/local-agent-harness
mkdir -p ~/my-run/tasks
cp $H/templates/harness.conf.example ~/my-run/harness.conf
# edit harness.conf: APP_DIR (a clean git repo), TASKS_DIR, OUT_DIR, VERIFY_CMD, ADAPTER
# write one Markdown file per task in ~/my-run/tasks (01-....md, 02-....md)
$H/harness/run.sh ~/my-run/harness.conf
```

A task file is a short ticket: the goal, the rules already decided, a **Done when**, and
optional `Check: <shell command>` lines, which must succeed for that task to pass:

```markdown
# Disk page: share bar

Show each folder's share of the total as a bar (class `progress`, see design/disque.html).
Use sharePercent() from src/lib/disk.ts; add a test for an empty total.

## Done when
- `npm test && npm run build` pass.

Check: grep -q 'class="progress"' src/pages/disk.astro
```

Results go to `OUT_DIR/results.tsv` (PASS / FAIL / SKIP, minutes, attempts), with the full
log of each session. `OUT_DIR/state.json` tells a live viewer what is running.

## Contents

| Path | What it is |
|---|---|
| `harness/run.sh` | The loop. Modes: `tickets` (independent tasks) and `chain` (phases of one feature, passing on a `HANDOFF.md`) |
| `harness/adapters/claude-ollama.sh` | Claude Code headless on Ollama. Another agent = another script with the same contract: `adapter.sh <prompt-file> <workdir> <log-file>` |
| `harness/checks/visual-diff.py` | Pixel comparison of a page against a mockup, with a `compare.png` the agent can open |
| `templates/` | Example config and the prompts that frame each session |
| `references/maquette.md` | Method for building an existing product from a mockup (in French) |
| `SKILL.md` | The whole workflow, as a Claude Code skill: installed with the skills_stock plugin (or this folder copied into `~/.claude/skills/`), Claude can prepare, run and review a harness run for you (in French) |
| `tests/` | `bash tests/run_test.sh`, `bash tests/test_adapter.sh`, `python3 -m pytest tests` |

## Limits

- Tested with one adapter (Claude Code), one model (Inkling 2 Mini) and one machine.
  Other models and agents should work through the adapter contract, but they have not
  been measured.
- A local model is slow: this is for work you can leave running, not for interactive use.
- The harness proves that your checks pass. How good it is depends on how good your
  checks are, and you still need to review the result.

## License

MIT, like the whole skills_stock repository (see [`LICENSE`](../../LICENSE)).
