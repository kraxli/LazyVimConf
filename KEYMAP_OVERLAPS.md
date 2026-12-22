# Überschneidungen: LazyVim-Tasten ↔ AstroNvim-Tasten (LazyVim-Config)

Stand: 2026-12-22. Gleiche Funktion, zwei Tasten: links deine Taste im AstroNvim-Stil, rechts LazyVims
eigene Taste, die zusätzlich weiter funktioniert. Echte Konflikte (eine Taste, zwei Funktionen) gibt es keine.

## `<leader>f` (deine) ↔ `<leader>s` (LazyVim)

| Funktion | Deine Taste | LazyVims Taste |
|---|---|---|
| Zeilen im Puffer durchsuchen | `<leader>f/` | `<leader>sb` |
| Befehle | `<leader>fc` | `<leader>sC` |
| Tastenbelegungen | `<leader>fk` | `<leader>sk` |
| Sprungliste | `<leader>fj` | `<leader>sj` |
| Letzten Picker wieder öffnen | `<leader>fx` | `<leader>sR` |
| Text suchen (grep) im Projekt / im aktuellen Ordner | `<leader>fw` / `<leader>fW` | `<leader>sg` / `<leader>sG` (und `<leader>/`) |
| Farbschemata | `<leader>fS` | `<leader>uC` |

## `<leader>l` (deine) ↔ `<leader>c` / `<leader>s` (LazyVim)

Diese Tasten gibt es nur in Puffern mit verbundenem Sprachserver.

| Funktion | Deine Taste | LazyVims Taste |
|---|---|---|
| Code-Aktion | `<leader>la` | `<leader>ca` |
| Umbenennen | `<leader>lr` | `<leader>cr` |
| Formatieren | `<leader>lf` | `<leader>cf` |
| LSP-Info | `<leader>li` | `<leader>cl` |
| Diagnose der Zeile | `<leader>ld` | `<leader>cd` |
| Alle Diagnosen | `<leader>lD` | `<leader>sd` |
| Symbole der Datei | `<leader>ls` | `<leader>ss` |
| Symbole im Projekt | `<leader>lG` | `<leader>sS` |
| Outline | `<leader>lS` | `<leader>cs` |

## Nur bei dir (keine LazyVim-Entsprechung)

- `<leader>fn` Benachrichtigungen (bei LazyVim auf `<leader>n`, das bei dir „neue Datei“ ist)
- `<leader>fo` Smart-Suche (Puffer, zuletzt geöffnet, Dateien)
- `<leader>fs` Rechtschreibvorschläge
- `<leader>ft` Terminal-Picker
- `<leader>fy` Yank-History
- `<leader>lR` / `<leader>lu` Verweise, `<leader>lh` Signatur
- `<leader>lt` / `<leader>lT` Inlay-Hints einfügen (Zeile / Puffer)
- `<leader>lI` Conform-Info

## LazyVims eigene Doppelungen (nicht durch dich entstanden)

| Funktion | Taste 1 | Taste 2 |
|---|---|---|
| Dateien suchen | `<leader>ff` | `<leader><space>` |
| Puffer | `<leader>fb` | `<leader>,` |
| Dateibaum (neo-tree) | `<leader>fe` / `<leader>fE` | `<leader>e` |
