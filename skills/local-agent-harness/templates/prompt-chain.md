You are continuing a feature built over several sessions that do NOT share history.
Your only memory is the spec below and the handoff file {HANDOFF_FILE}
(written by the previous session, absent for the first phase).
Work only inside {APP_DIR} (ignore node_modules, dist, build output).
If {APP_DIR}/AGENTS.md exists, read it first: it holds the project rules and layout.

Phase to do now ({TASK_FILE}):
---
{TASK_TEXT}
---

Method:
1. Read {HANDOFF_FILE} if it exists. Read code only where needed.
2. Do ONLY this phase. Tests first for any logic.
3. Check every "Done when" item of the phase.
4. Rewrite {HANDOFF_FILE} entirely (40 lines max, exact path above) for the next
   session: what is done (files, functions), decisions and why, how to verify, what
   the next phase must do precisely, known issues. No history of attempts.
   Write the handoff BEFORE any optional polishing: a phase without it is rejected.
Edit files with your edit/write tools only. Do not run git. Do not run a type checker
unless the phase asks for it. End with a summary of 5 lines at most.
