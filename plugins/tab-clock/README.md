# tab-clock

Shows in the terminal tab what Claude is doing, and for how long:

| Tab | Meaning |
|---|---|
| `◐ 1:31 · Website ⎇ feature · Topic` | Claude is working, for 1 min 31 s so far |
| `⏸ 1:31 · Website ⎇ feature · Topic` | Claude is waiting for you, e.g. to approve a command |
| `✳ 2:30 · Website ⎇ feature · Topic` | done; the last answer took 2 min 30 s |

<table>
  <tr>
    <th>Working</th>
    <th>Waiting for you</th>
    <th>Done</th>
  </tr>
  <tr>
    <td><img src="docs/working.png" width="260" alt="Highlighted tab shows ◐ 0:08 — Claude is working"></td>
    <td><img src="docs/waiting.png" width="260" alt="Highlighted tab shows ⏸ 0:20 — Claude is waiting for an approval"></td>
    <td><img src="docs/done.png" width="260" alt="Highlighted tab shows ✳ 0:30 — the answer took 30 seconds"></td>
  </tr>
</table>

<sub>The terminal panel in VS Code. The highlighted tab passes through all three
states; the tab below it is a second session that keeps working meanwhile.</sub>

**Why:** one glance at the tab tells you whether switching to another task is
worth it — without opening the session, and without a notification that
interrupts you.

## Install

In a shell (not inside a Claude session):

```
claude plugin marketplace add DrAndreasEisele/claude-plugins
claude plugin install tab-clock@dr-andreas-eisele
```

Then start `claude`, open a session and run:

```
/tab-clock:setup
```

Setup finds out which of three one-time settings outside the plugin are
still needed, asks you **once** to confirm them, then which blocks the tab
shows and in which order. It backs up every file and lists all changes at the
end:

| Setting | Why |
|---|---|
| Switch off Claude Code's own tab title | Claude Code writes the title itself; with both writing, the tab would flicker. The plugin shows the same information plus the clock. |
| VS Code only: show the title a program sets, the folder only once | By default VS Code labels a tab with the program name (`zsh`, `node`, a version number) and ignores titles. Other terminals show titles already. |
| A small shell function in `~/.zshrc` or `~/.bashrc` | Names a new tab `✳ Claude Code` right away; otherwise it shows the shell's own title until your first prompt. |

Afterwards, open a **new** terminal tab and start a **new** session. To undo
everything: `/tab-clock:remove`.

**Only new sessions get the clock.** A session keeps the plugins and settings
it started with. Sessions that already existed before setup — also when you
reopen them later — keep showing Claude Code's own title without a clock.

## Where it works

- macOS and Linux, in any terminal that shows window titles: Terminal,
  iTerm2, GNOME Terminal, Konsole, and the terminal inside VS Code and its
  forks. In tmux only with `set -g set-titles on`.
- **Not** in the chat panel of the VS Code extension, in the desktop app, in
  Claude Chat or in Cowork: there is no tab there. Setup checks this first
  and stops with a message when it is not run from a terminal. Windows is not
  supported.
- Needs only `bash` and standard tools that both systems ship with.
- **Your own hooks stay untouched.** The plugin adds five hooks next to yours
  and changes none of them; they print nothing and never block. Only another
  hook that also sets the tab title would compete with it — setup checks for
  that and tells you.

## Accuracy and limits

- The clock counts in whole seconds from the moment you send the prompt; it
  can differ from Claude's own "Worked for …" by up to one second.
- **What the tab shows, and in which order, is yours to choose** in setup:
  from the blocks clock, folder, branch and topic, e.g.
  `◐ 1:31 · Website ⎇ feature` (the default) or
  `◐ 1:31 · Website ⎇ feature · Login form errors`. Run `/tab-clock:setup`
  again to change it; it is stored as `TAB_CLOCK_FORMAT` in the `env` block of
  `~/.claude/settings.json`.
  - **folder:** the project folder; in a git worktree `repo/worktree`, e.g.
    `Website/feature-x`.
  - **branch:** `⎇ branch`, only when it is not `main` or `master`.
  - Folder and branch follow along while Claude works: a branch switch or a
    move into a worktree shows within about 5 seconds.
  - **topic** (only if you choose it): a name you set with `/rename` wins,
    then Claude Code's automatic title. Claude Code rarely writes that one
    while its own tab title is off, so the plugin asks **Haiku** once per
    session for a short title from your first prompt (slash commands and very
    short prompts are skipped). This sends the first 1,000 characters of that
    prompt a second time, as a separate `claude -p` call with your own login:
    no tools, no MCP servers, not saved as a session; your own, project and
    plugin hooks do not run on it, so a title never sets off another hook;
    hooks from managed settings still apply. About 4,000 tokens (≈ 0.1 cent),
    2–5 s. After a short first answer the
    tab adds the title as soon as it arrives. Without `topic` in the format,
    Haiku is never asked.
- It recognises Esc and the session name from the entries Claude Code writes
  to its transcript. If a Claude Code update changes that format, at worst the
  topic is missing, or after Esc the clock keeps running until your next
  prompt.
- When Claude hands work to a background task (a long build, a wait, a
  background agent), it ends its turn and the tab shows `✳` although the task
  is still running. When the task reports back, Claude continues on its own;
  the tab stays at `✳` until your next prompt.
- When an API error ends the turn — for example a used-up usage limit — the
  tab shows `✳` as well; the error itself is in the session.
- While Claude works, one small background process per session runs the
  clock. It ends by itself when the answer is done, interrupted, a new
  prompt starts, or the session closes.

## Files on your machine

`/tab-clock:setup` always changes these user-level files, also when the plugin was installed with `--scope local`.

| Path | What | Written by |
|---|---|---|
| `<plugin folder>/hooks/hooks.json` | **the hooks:** run the script when you send a prompt, when Claude waits for you, finishes or stops on an error, or the session ends | plugin install |
| `<plugin folder>/scripts/tab-clock.sh` | sets the tab title, runs the clock | plugin install |
| `~/.claude/settings.json` → `env.CLAUDE_CODE_DISABLE_TERMINAL_TITLE`, `env.TAB_CLOCK_FORMAT` | Claude Code's own tab title off; what the tab shows, in which order | `/tab-clock:setup` |
| VS Code user `settings.json` → `terminal.integrated.tabs.title`, `terminal.integrated.tabs.description` (Remote-SSH: the remote's `~/.vscode-server/data/Machine/settings.json`) | tabs show the title a program sets; the description drops the folder, which the title already shows — VS Code users only | `/tab-clock:setup` |
| `~/.zshrc` or `~/.bashrc`, block between `# >>> tab-clock >>>` and `# <<< tab-clock <<<` | names a new tab before the first prompt | `/tab-clock:setup` |
| `<file>.bak-tab-clock-<time>` next to each changed file | backup before every change | setup and remove |
| `tab-clock-<user id>/<session>.run`, `.state`, `.done`, `.topic`, `.prompt` in `$XDG_RUNTIME_DIR` (Linux), else `$TMPDIR` (macOS) or `/tmp` | current turn and state of a running session; with topic, the first prompt until Haiku has answered, and the title; deleted when the turn or session ends. The folder is readable only by you; if it belongs to someone else, the plugin does nothing | the hooks and the clock, while they run |

`/tab-clock:remove` takes out the settings and the shell block; a VS Code tab
description that setup shortened is restored from the backup setup made, unless
you changed it since. `<plugin folder>` is
`~/.claude/plugins/cache/dr-andreas-eisele/tab-clock/<version>/`.
Installing a plugin also adds entries that Claude Code itself manages —
see [Files on your machine](../../README.md#files-on-your-machine) in the main
README.
