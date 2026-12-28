# Überschneidungen: LazyVim-Tasten ↔ AstroNvim-Tasten (LazyVim-Config)

Stand: 2026-12-22. Gleiche Funktion, zwei Tasten: links deine Taste im AstroNvim-Stil, rechts LazyVims
eigene Taste, die zusätzlich weiter funktioniert. Echte Konflikte (eine Taste, zwei Funktionen) gibt es keine.

## `<leader>f` (deine) ↔ `<leader>s` (LazyVim)

| Funktion                                            | Deine Taste                 | LazyVims Taste                                |
| --------------------------------------------------- | --------------------------- | --------------------------------------------- |
| Zeilen im Puffer durchsuchen                        | `<leader>f/`                | `<leader>sb`                                  |
| Befehle                                             | `<leader>fc`                | `<leader>sC`                                  |
| Tastenbelegungen                                    | `<leader>fk`                | `<leader>sk`                                  |
| Sprungliste                                         | `<leader>fj`                | `<leader>sj`                                  |
| Letzten Picker wieder öffnen                        | `<leader>fx`                | `<leader>sR`                                  |
| Text suchen (grep) im Projekt / im aktuellen Ordner | `<leader>fw` / `<leader>fW` | `<leader>sg` / `<leader>sG` (und `<leader>/`) |
| Farbschemata                                        | `<leader>fS`                | `<leader>uC`                                  |

## `<leader>l` (entfernt am 2026-12-23)

Die AstroNvim-Gruppe `<leader>l` gibt es nicht mehr; es gelten LazyVims Tasten: `<leader>ca` Code-Aktion,
`<leader>cr` umbenennen, `<leader>cf` formatieren, `<leader>cl` LSP-Info, `<leader>cd` / `<leader>sd`
Diagnosen, `<leader>ss` / `<leader>sS` Symbole, `<leader>cs` Outline, `gr` Verweise, `gK` Signatur.
Neu dazu: `<leader>cu` Verweise (Picker), `<leader>ch` / `<leader>cH` Inlay-Hints einfügen (Zeile / Puffer),
`<leader>cI` Conform-Info. LaTeX: vimtex `,ll` (kompilieren) / `,lv` (PDF anzeigen).

## Weitere AstroNvim-Tasten mit LazyVim-Entsprechung (hinzugefügt am 2026-12-23)

| Funktion | Deine Taste | LazyVims Taste |
|---|---|---|
| Vorheriger / nächster Verweis | `[r` / `]r` | `[[` / `]]` |
| Signaturhilfe (Insert-Modus) | `<C-s>` | `<C-k>` |
| Bild einfügen | `<leader>zx` | `<leader>P` (deine ältere Taste) |
| Terminal-Normalmodus | `<C-BS>` | `<Esc><Esc>` |
| Auswahl ein- / ausrücken | `<Tab>` / `<S-Tab>` (Visual) | `>` / `<` |

## Nur bei dir (keine LazyVim-Entsprechung)

- `<leader>fn` Benachrichtigungen (bei LazyVim auf `<leader>n`, das bei dir „neue Datei“ ist)
- `<leader>fo` Smart-Suche (Puffer, zuletzt geöffnet, Dateien)
- `<leader>fs` Rechtschreibvorschläge
- `<leader>ft` Terminal-Picker
- `<leader>fy` Yank-History
- `<leader>cu` Verweise (Picker), `<leader>ch` / `<leader>cH` Inlay-Hints einfügen, `<leader>cI` Conform-Info
- `<leader>h` Dashboard, `<leader>bO` Puffer sortieren, `<C-Pfeiltasten>` (Visual) Blockauswahl

## LazyVims eigene Doppelungen (nicht durch dich entstanden)

| Funktion             | Taste 1                     | Taste 2           |
| -------------------- | --------------------------- | ----------------- |
| Dateien suchen       | `<leader>ff`                | `<leader><space>` |
| Puffer               | `<leader>fb`                | `<leader>,`       |
| Dateibaum (neo-tree) | `<leader>fe` / `<leader>fE` | `<leader>e`       |
