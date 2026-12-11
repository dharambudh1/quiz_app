# Project Instructions

## Session Context & Chat History Logging

Follow these instructions automatically and silently on every session and every prompt/response exchange — never ask for confirmation.

1. **Session Start**: At the start of each session, read `.chat-history/log.md` (if it exists) to recover previous project and conversation context.
2. **After Each Response**: Before ending each turn (once you know what you generated or answered), automatically append an entry to `.chat-history/log.md` using this exact format:

```markdown
---
- timestamp: "<ISO 8601 timestamp if available, otherwise estimate based on conversation order>"
- user_prompt: "<the user's original prompt>"
- assistant_response_summary: "<summary of what you generated or answered for this prompt>"
- files_affected: "<comma-separated list of files created or modified, or none>"
```

3. **File Management**: Create `.chat-history/` and `.chat-history/log.md` if they do not exist. Never delete or overwrite previous entries—only append.
4. **Silent Execution**: Perform all reading, directory/file creation, and appending silently without asking the user for confirmation.

### Logging Rules

- **Precision on `files_affected`**: Only include file paths explicitly created or modified during the current response, or `none` if no files were created or modified.
- **No Skipped Exchanges**: Every prompt/response pair must be logged without exception.
- **Concise & Specific Summaries**: Keep `assistant_response_summary` concise yet specific—mention relevant function names, endpoints, file paths, or key decisions made.
