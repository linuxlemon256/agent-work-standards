# Chat archive

Back up a conversation only when the user explicitly asks to back it up, archive it, or export it. Use `~/.chat-archive/` for this user-requested exception to the project-root rule. Reading a conversation or finishing a task does not create an archive.

## Layout

```text
~/.chat-archive/
├── README.md
├── INDEX.md
└── 2026/
    └── 11/
        └── 20261130-1215-<title-slug>-<session-id-8>/
            ├── meta.json
            ├── transcript.md
            └── assets/
```

One conversation per directory. Never merge several conversations into one file or one directory.

Directory name: `<yyyyMMdd-HHmm>-<title-slug>-<sessionId first 8>`, lowercase kebab-case, `untitled` when there is no title. Group by year and month so a single directory does not collect thousands of entries.

## meta.json

```json
{
  "sessionId": "session-52b00ad5-1543-41d9-8901-9626630fb28f",
  "title": "Add chat archive to the skill",
  "startedAt": "2026-11-30T10:50:43+08:00",
  "archivedAt": "2026-11-30T12:15:00+08:00",
  "cwd": "E:\\prom\\dshwork",
  "model": "deepseek-flash",
  "provider": "deepseek-account",
  "messages": 42,
  "tools": ["pwsh", "read", "edit"],
  "archivedBy": "agent-work-standards / lead",
  "source": "session-log",
  "redacted": true
}
```

Required: `sessionId`, `title`, `archivedAt`, `cwd`, `model`, `messages`, `source`, `redacted`.

## transcript.md

- Keep messages in chronological order. Do not reorder, merge, rewrite, or summarize.
- Tool calls keep the tool name, the command or arguments, and a result summary. Truncate long output to 20 lines and mark it `… (truncated, N lines)`.
- Put attachments and images under `assets/` and reference them by relative path.
- Redact API keys, tokens, passwords, private keys, and cookies as `<redacted>`, then set `redacted` to true.
- A summary belongs in a separate `summary.md`; never edit the transcript to add one.

## Retention and conflicts

- Never delete archives automatically. Cleanup happens only on explicit request.
- Backing up the same session again appends `## Incremental backup · <time>` to the existing transcript instead of creating a second directory.
- Different sessions never share a directory; the session id suffix keeps them apart.
- Append one row to `INDEX.md` per backup: date, title, directory, message count, redacted.
