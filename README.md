# dotfiles

Arch Linux + Hyprland setup, symlinked into `$HOME` with GNU stow.

## Contents

| Area | Files |
|---|---|
| Desktop | `.config/hypr` (Hyprland `hyprland.lua`, hypridle, hyprlock, hyprpaper), `.config/waybar`, `.config/walker`, `.config/elephant` |
| Terminal | `.config/alacritty`, `.config/fish` |
| Editor | `.config/nvim` |
| Git | `.gitconfig`, `.config/git/ignore`, `.config/lazygit` |
| Claude Code | `.claude/CLAUDE.md` (personal instructions), `.claude/statusline.sh` |
| Planning | `.taskrc`, `.config/taskwarrior-tui` (number-key shortcut scripts), `.local/bin/tw-*`, `.config/systemd/user/tw-pr-sync.*` |
| Packages | `pkglist.txt`, repo-only (not stowed) |

Not tracked on purpose: `~/.claude/settings.json` (Claude Code rewrites it), `fish_variables`, htop (rewrites its config, breaking the link), anything with credentials (`gh`, `gcloud`, `aws`, `ssh`).

## Install

```sh
sudo pacman -S --needed git stow
git clone https://github.com/rudenkoRD/dotfiles.git ~/.dotfiles   # SSH host alias isn't set up yet on a fresh machine
cd ~/.dotfiles

# packages
sudo pacman -S --needed - < <(sed -n '/^# aur/q;/^[^#]/p' pkglist.txt)
yay -S --needed $(sed -n '/^# aur/,$p' pkglist.txt | grep -v '^#')

# links: dry run first, then for real
stow -n -v --no-folding .
stow -v --no-folding .

chsh -s /usr/bin/fish
```

Always use `--no-folding`. Without it, stow links whole directories (e.g. `~/.claude`) when they don't exist yet, and apps then write their runtime state into this repo.

If stow reports a conflict, a real file already exists at the target. Move it aside, or run `stow --adopt --no-folding .`, which pulls it into the repo; check `git diff` afterwards.

### After install

- Claude Code workflow plugin (private repo, `gh auth login` first): `claude plugin marketplace add rudenkoRD/ai-kit && claude plugin install dev@ai-kit`.
- Planning: `echo <claude workspace dir> > ~/.config/tw-claude.conf` (untracked, default `$HOME`), `systemctl --user enable --now tw-pr-sync.timer`.
- Per-repo review base for `<leader>vr` in nvim: `git config review.base origin/staging` (default `origin/main`).

## Planning

Taskwarrior is the day plan; each task can own a Claude session (session id = task uuid).

- Description starts with the ticket key: `ABC-123 short title`.
- Tag picks what `tw-claude` runs: `+groom` → `/dev:groom KEY`, `+impl` → `/dev:implement KEY`, `+review` → `/dev:review KEY`, `+qa` → `/dev:qa-summary KEY`; anything else → plain `claude` with description and notes.
- Annotations are notes for Claude: all of them on first start, only new ones on resume.
- taskwarrior-tui keys: `1` today, `2` tomorrow, `3` unschedule, `4` start/resume Claude, `5` open link (`pr:` or first URL in notes).
- `tw-pr-sync` (timer, 10 min): review requests → `+review` tasks for today with a notification; done once no longer requested.
- Evening planning: `/dev:plan` (ai-kit) in the workspace.

## Adding a config

```sh
mkdir -p ~/.dotfiles/.config/<app>
mv ~/.config/<app>/<file> ~/.dotfiles/.config/<app>/
cd ~/.dotfiles && stow -v --no-folding .
```

Track individual files, not app state directories. If a package is needed, add it to `pkglist.txt`. Before committing, grep for secrets and work references.

## Remove links

```sh
cd ~/.dotfiles && stow -D .
```
