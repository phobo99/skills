---
name: dotfiles-keeper
description: >-
  Keeps pho1vs4's dotfiles repo (~/dotfiles: Homebrew Brewfile, GNU Stow
  packages, mise toolchain, editor extension lists, docs) in sync with the
  Mac, records every change in CHANGELOG.md, and protects a provisioned
  daily-driver Mac from a full bootstrap re-run. Use whenever the user
  installs, removes or upgrades a tool or app (brew, cask, mise, npm -g,
  editor extension), edits a shell / git / editor / agent config, asks to
  update, sync, check or restore dotfiles, asks to run bootstrap / setup on
  a machine, or says things like "cập nhật dotfiles", "vừa cài thêm",
  "ghi lại thay đổi", "chạy bootstrap", even from a different project.
license: MIT
compatibility: macOS with Homebrew, GNU Stow, git; repo at ~/dotfiles (or $DOTFILES_DIR)
metadata:
  author: pho1vs4
  version: "1.0"
---

# Dotfiles keeper

> Personal skill. It assumes one developer's dotfiles layout and habits.

The dotfiles repo exists so a new Mac needs one command, not a day of
reinstalling. That only works if the repo keeps up with the main Mac, and the
main Mac usually runs ahead of it (new tools, tweaked configs). So this skill
moves changes **from the machine into the repo**, writes down why, and never
lets the repo flatten the machine.

## Hard limits

- **Never run `./bootstrap.sh` on a provisioned Mac** (no flag, or `--force`)
  unless the user explicitly asks for a full re-run *after* seeing the
  `--check` report and confirming. A provisioned Mac has
  `~/.config/dotfiles/provisioned` or a `~/.zshrc` that links into the repo.
  The script refuses on its own; do not work around it.
- **Never apply wholesale** on a provisioned Mac: no `brew bundle install`,
  no `brew bundle cleanup --force`, no `stow` of every package, no
  `stow --adopt` (it overwrites repo files with machine files). Apply one
  named item at a time.
- **Never copy secrets into the repo.** Before tracking a new config file,
  read it for tokens, keys, auth state, hostnames that should stay private.
  Run `scripts/check-secrets.sh` before reporting done.
- **Do not commit or push** unless asked. When asked, use the `ship-it` skill.
- Everything written into the repo is English.

## 0. Locate and look

```bash
DOT="${DOTFILES_DIR:-$HOME/dotfiles}"
git -C "$DOT" status --short
"$DOT/scripts/check-drift.sh"      # read-only; exit 1 means drift
```

`check-drift.sh` reports Stow links (`ok`, `real-same`, `real-diff`,
`missing`, `foreign`), Brewfile vs installed (both directions), the mise
config, editor extensions and uncommitted repo changes. If the script is
missing (older checkout), do the same checks by hand with
`brew bundle check --no-upgrade --verbose`, `brew bundle cleanup` (lists
only, without `--force`), `readlink` on each Stow target and `diff`.

Then decide which direction each item goes. Ask the user when unsure; a
tool installed on the machine may be a keeper or a one-off experiment.

## 1. Capture: machine -> repo (the common case)

| Machine change | Repo change |
|---|---|
| `brew install` / `brew install --cask` / `brew tap` | `Brewfile`: add `tap` / `brew` / `cask` in the matching section, keep the file's ordering and comments |
| `brew uninstall` | remove the line from `Brewfile` |
| `mise use -g tool@version` | copy the pin into `mise/.config/mise/config.toml` (the live file may be a real file, not a link) |
| VS Code / Cursor extension | `editors/vscode-extensions.txt` / `editors/cursor-extensions.txt` (and `vscode "<id>"` in `Brewfile` if that is where the repo keeps them) |
| Edited a config that is already a Stow link | nothing to copy: the repo file *is* the file. Just review `git diff` |
| Edited config that is a real file (`real-diff`) | decide with the user which side wins; copy machine -> repo, or back up and `stow` that one package |
| New config worth tracking | new Stow package mirroring the `$HOME` path (`pkg/.config/tool/file`), secret check, then `stow -n -v --target "$HOME" --no-folding pkg` before the real `stow`; add the package to `packages=(...)` in `bootstrap.sh` and `check-drift.sh` |
| App state that cannot be tracked (logins, licenses, profiles) | a line in `docs/manual-app-state.md` |
| Tool versions changed noticeably | update `docs/inventory.md` |

## 2. Apply: repo -> provisioned machine (one item at a time)

For drift where the repo is right and the machine is behind:

- Missing formula / cask: `brew install <name>` / `brew install --cask <name>`.
- Missing editor extension: `code --install-extension <id>`.
- Stow target `missing` or `real-diff` (repo wins): back up the real file
  (`mv file file.bak-<timestamp>`), run `stow -n -v` for that package, then
  `stow --target "$HOME" --no-folding <package>`.
- mise pins: `mise install`.

Say what you are about to run before running anything that installs or moves
files, and only run what the user's request covers.

## 3. New Mac

Only on a machine that is genuinely fresh (no marker, `~/.zshrc` not a link
into the repo) is `./bootstrap.sh` the right tool. Confirm with the user that
this is a new machine, then run it.

## 4. Record it in CHANGELOG.md

Every repo change gets a line, because git history shows *what* changed but
not *why*, and the user restoring a machine months later needs the why.

```markdown
## 2026-12-14

### Added
- `go` (brew) for the buf / protobuf toolchain in the trading backend.

### Changed
- Starship: show git stash count on line 1.

### Removed
- `colima`: Docker Desktop replaced it.
```

- Newest date first; reuse today's heading if it exists. Use the real date
  (`date +%Y-%m-%d`).
- Sections: Added, Changed, Removed, Fixed. One line per change, starting
  with the thing (`Brewfile`, file path, tool) and ending with the reason.
- Also record deliberate machine-only decisions ("`xcodes` stays
  machine-only: only needed for one client project"), so a future restore
  does not treat them as forgotten.
- If the reason is unknown, ask the user rather than inventing one.

## 5. Verify and report

Run `scripts/check-drift.sh` again, `scripts/check-secrets.sh` and
`git -C "$DOT" diff --check`, then report in the user's chat language:

~~~markdown
**Captured into dotfiles**
- Brewfile: + cask `cursor`
- mise: node 24.22.1 -> 24.23.0
**CHANGELOG.md:** 2026-12-14, 2 lines
**Left on the machine only:** `go` (you said: experiment)
**Drift after:** none, or the remaining items
**Not done:** commit / push (say "ship it" when ready)
~~~
