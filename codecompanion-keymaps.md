# CodeCompanion alongside sidekick: keymap proposal

Status: implemented in `lua/plugins/codecompanion.lua` (2026-12-20); see `DEVIATIONS.md`.

Keep `<leader>a` for sidekick and give CodeCompanion its own prefix, **`<leader>C`**, using the same second
letter for the same action. So `a` means "the CLI agent in a terminal" and `C` means "CodeCompanion in a
buffer". `<leader>C` and `<C-,>` are both unused in the running config.

## Keymaps

| Action | Sidekick (unchanged) | CodeCompanion (new) |
|---|---|---|
| Toggle, any mode | `<C-.>` | `<C-,>` |
| Toggle | `<leader>a<CR>` | `<leader>C<CR>`: chat |
| Select | `<leader>as`: CLI | `<leader>Cs`: adapter/model for a new chat |
| Send this / selection | `<leader>at` / `<leader>av` | `<leader>Ct` / `<leader>Cv`: add to chat |
| Send file | `<leader>af` | `<leader>Cf`: add buffer to chat |
| Prompt library | `<leader>ap` | `<leader>Cp`: action palette (normal and visual) |
| Detach / close | `<leader>ad` | `<leader>Cd`: close chat |
| Inline edit | none | `<leader>Ci`: prompt, then edit in place (normal and visual) |
| New chat | none | `<leader>Cn` |
| Generate `:` command | none | `<leader>C:` |

## Why not put both under `<leader>a`?

It already has 15 keys, and the useful letters (`a c s d t f v p`) are taken. CodeCompanion would end up with
arbitrary letters, or an extra keystroke under something like `<leader>ai…`.

## Splitting the work

- **Sidekick:** agentic, multi-file work with Claude, Copilot CLI or Antigravity.
- **CodeCompanion:** inline edits, quick questions about a selection, and chats you want to edit as a buffer.
- **Completion:** stays with copilot.lua and blink; CodeCompanion doesn't need to touch it.

## Implementation notes

- **Chat buffer keys:** `q` hides the chat and `<C-c>` stops the request (plugin defaults: stop / close).
- **`<leader>Ct`** in normal mode adds the current line.
- **`<leader>Cs` and `<leader>Cf`** are small Lua helpers in the plugin file.
- **Adapter:** `copilot`, the plugin's default. The HTTP adapters for Claude and Gemini need API keys.
