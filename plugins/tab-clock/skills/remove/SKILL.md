---
name: remove
description: This skill should be used when the user wants to switch off or remove the tab-clock plugin — "remove tab-clock", "turn off the tab timer", "undo tab-clock setup", "Tab-Uhr entfernen". It undoes exactly what the setup skill changed, nothing else, and ends with a list of every change.
metadata:
  version: 0.5.1
---

# Remove tab-clock

Undo the settings from `/tab-clock:setup`. Write to the user in English,
briefly. Remove only what setup added.

## Procedure

### 1. Find the changes

Check each file; leave out what is already undone.

1. **`~/.claude/settings.json`:** delete the keys
   `CLAUDE_CODE_DISABLE_TERMINAL_TITLE` and `TAB_CLOCK_FORMAT` from `env`;
   remove `env` itself only if it is empty afterwards. *Why: Claude Code then
   writes its own tab title again — spinner and topic, without the clock.*
2. **Shell file** (`~/.zshrc` or `~/.bashrc`): delete the block from
   `# >>> tab-clock >>>` to `# <<< tab-clock <<<`, markers included, and the
   one empty line directly before it, if there is one (setup added it). If
   the markers are missing, change nothing and say so. This command does it,
   with `f` the file:

   ```sh
   awk '
     /^# >>> tab-clock >>>$/ { skip = 1; hold = 0; next }
     skip { if (/^# <<< tab-clock <<<$/) skip = 0; next }
     hold { print "" ; hold = 0 }
     /^$/ { hold = 1; next }
     { print }
     END { if (hold) print "" }
   ' "$f" > "$f.tmp-tab-clock" && cat "$f.tmp-tab-clock" > "$f"; rm -f "$f.tmp-tab-clock"
   ```
3. **VS Code settings** (on Remote-SSH in
   `~/.vscode-server/data/Machine/settings.json`). Edit as text; the file may
   contain comments and trailing commas.
   - `terminal.integrated.tabs.description`: the setup backups of this file
     (`<file>.bak-tab-clock-*`) hold the value from before setup. Take the
     **oldest** backup and look at its description:
     - **It had a value:** shorten it by the rule from `/tab-clock:setup`
       step 1b (remove only `${cwdFolder}` or `${cwd}` and a dangling
       `${separator}`). If the current value equals the result, put the
       backup's value back. If the current value is something else, the user
       changed it since: leave it and say so. If the rule leaves the backup's
       value unchanged, there is nothing to restore.
     - **It had none** (or there is no backup): if the current value is
       exactly `${task}${separator}${local}`, delete the key — VS Code's
       default then shows the folder again. If it has another value, leave it
       and say so.
   - `terminal.integrated.tabs.title`: ask whether to keep it. *Why keep it:
     without it, VS Code shows only the program name in the tab, and Claude
     Code's own title stays invisible too. It may also have been there before
     setup.*

### 2. Confirm the changes

Use this text as the question itself, with one line for each change still
needed, as **one** AskUserQuestion question. Write it as plain lines, exactly
in this shape — **no table, no code block and no running paragraph**: the
question box shows them unformatted, and each change must stand on its own
line.

```
Please confirm — tab-clock undoes these changes:
• ~/.claude/settings.json — Claude Code writes its own tab title again
• ~/.zshrc — the function that names new tabs is removed
• <VS Code file> — the tab description is <restored to "<original>" | removed>
Backups first. Claude Code may ask once more per file.
```

Use `~/.bashrc` when that is the file. Options: `Yes, make these changes`,
`Cancel`. On `Cancel`, change nothing and stop. Only if VS Code settings are
in the list, ask a second question, on its own, whether to keep
`terminal.integrated.tabs.title`.

### 3. Make the changes, then summarise

Back up every file first as `<file>.bak-tab-clock-<YYYYMMDD-HHMMSS>` (all
backups in one command), then write. End with the list of changes — file,
change, backup — and the last step: run
`claude plugin uninstall tab-clock@dr-andreas-eisele` in a shell, then open a
new terminal tab.
