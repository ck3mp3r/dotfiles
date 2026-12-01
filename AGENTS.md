# AGENTS.md — dotfiles

nix-darwin + home-manager configuration for this workstation. The repo lives at
`~/.config/dotfiles` and is applied to the machine by `bin/hm`.

## Ceremonies that do NOT apply here

- **c5t tasks are not required.** Do not create projects, task lists, or tasks for
  work in this repo. Make the change directly.
- **No branching ceremony.** This is a personal config repo: commit directly to
  `main`, never to a feature branch, and do not pull before every edit. Ask
  before you commit.

These two exemptions apply to this repository only. They do not relax anything else.

## Layout

- `modules/darwin.nix` — system-level (nix-darwin) configuration
- `modules/home.nix` — home-manager entry point; its `imports` list wires every module
- `modules/programs.nix` — shared `programs.*` settings, imported by `home.nix`
- `modules/programs/<name>/` — one directory per program: `default.nix` plus its assets
- `bin/` — helper scripts (`hm`, `numlify`)
- `secrets/secrets.yaml` — sops-encrypted secrets

## Editing rules

- Add a program: create `modules/programs/<name>/default.nix`, then add
  `./programs/<name>` to the `imports` list in `modules/home.nix`.
- Install files through `home.file`. Never copy files into `~/.config` by hand.
- Never print, log, or commit secrets. `secrets/secrets.yaml` is sops-encrypted.
- Scripts use Nushell only. No bash, python, sed, or awk one-offs.
- One `edit` per file. No batch rewrite scripts.
- Read the neighbouring module before you write a new one and copy its structure.

## Verify

- `bin/hm switch` — apply as the current user, no sudo
- `bin/hm switch --system` — apply the full nix-darwin configuration, needs sudo
- Markdown and asset-only edits need no build. State that you did not build.

## Style

- Comment `default.nix` files only where the wiring is not obvious.
- Keep module options minimal; prefer `home.file` and `programs.*` settings over
  custom shell hooks.
