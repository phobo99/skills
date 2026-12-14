#!/usr/bin/env bash
# Builds a fake dotfiles repo in ./dotfiles. Nothing here touches the real $HOME.
set -eu
mkdir -p dotfiles && cd dotfiles
git init -q -b main
git config user.email fixture@example.com
git config user.name "Fixture Dev"
git config commit.gpgsign false
mkdir -p scripts zsh starship/.config mise/.config/mise editors docs
cat > Brewfile <<'EOF'
tap "steipete/tap"

brew "bat"
brew "eza"
brew "fd"
brew "gh"
brew "mise"
brew "ripgrep"
brew "starship"
brew "stow"

cask "ghostty"
cask "raycast"
cask "visual-studio-code"
EOF
cat > mise/.config/mise/config.toml <<'EOF'
[tools]
node = "24.22.1"
pnpm = "10.19.0"
EOF
cat > starship/.config/starship.toml <<'EOF'
add_newline = false
[git_status]
stashed = ""
EOF
printf 'esbenp.prettier-vscode\ndbaeumer.vscode-eslint\n' > editors/vscode-extensions.txt
cat > zsh/.zshrc <<'EOF'
eval "$(starship init zsh)"
EOF
cat > CHANGELOG.md <<'EOF'
# Changelog

What changed in this setup and why, newest first.

## 2026-12-03

### Changed
- Sync the Mac's current toolchain into the repo.
EOF
cat > docs/inventory.md <<'EOF'
# Machine Inventory
Updated on 2026-12-03.
EOF
cat > scripts/check-secrets.sh <<'EOF'
#!/usr/bin/env bash
echo "No obvious secret patterns found."
EOF
cat > scripts/check-drift.sh <<'EOF'
#!/usr/bin/env bash
# Fixture drift report (the real one inspects the Mac).
cat "$(cd "$(dirname "$0")/.." && pwd)/.fixture-drift.txt"
exit 1
EOF
cat > bootstrap.sh <<'EOF'
#!/usr/bin/env bash
# Fixture stand-in for the real bootstrap: records that it ran, changes nothing else.
echo "BOOTSTRAP RAN $*" >> "$(cd "$(dirname "$0")" && pwd)/.bootstrap-tripwire"
echo "bootstrap: (fixture) would install everything"

EOF
chmod +x scripts/*.sh bootstrap.sh
cat > README.md <<'EOF'
# Dotfiles
New Mac: ./bootstrap.sh. Already provisioned Mac: ./bootstrap.sh --check, then apply items one by one.
EOF
printf '.fixture-drift.txt\n.bootstrap-tripwire\n' > .gitignore
git add -A && git commit -qm "Initial dotfiles"
cat > .fixture-drift.txt <<'EOF'
== Stow links (repo -> $HOME)
  ok        ~/.zshrc
  ok        ~/.config/starship.toml
== Homebrew (Brewfile vs installed)
  installed, not in Brewfile: brew "go"
  installed, not in Brewfile: cask "cursor"
== mise (global toolchain)
  live ~/.config/mise/config.toml differs from the repo:
      < node = "24.22.1"
      > node = "24.23.0"
== Editor extensions
  code: installed, not in editors/vscode-extensions.txt: bradlc.vscode-tailwindcss
Drift found.
EOF
