You are fixing ONE ticket in a fresh session. You have no memory of other sessions.
Work only inside {APP_DIR} (ignore node_modules, dist, build output).
If {APP_DIR}/AGENTS.md exists, read it first: it holds the project rules and layout.

Ticket ({TASK_FILE}):
---
{TASK_TEXT}
---

Method:
1. Write the failing test(s) first and run them to see them fail.
2. Make the smallest code change that makes them pass.
3. Check every "Done when" item of the ticket.
Edit files with your edit/write tools only. Do not run git. Do not run a type checker
unless the ticket asks for it. End with a summary of 5 lines at most.
