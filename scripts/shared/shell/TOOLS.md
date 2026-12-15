# Shell Tools Quick Reference

## Core Replacements
| Command | Tool | Description |
|---------|------|-------------|
| `ls` | eza | Modern ls with icons |
| `ll` | eza -al | Long listing |
| `lt` | eza --tree | Tree view |
| `cat` | bat | Syntax highlighting |
| `top` | btop | System monitor |
| `vim/nano` | micro | Easy editor |

## Standalone Tools
| Command | Description |
|---------|-------------|
| `rg` | ripgrep: fast search (grep stays grep) |
| `fd` | Fast file finder (find stays find) |
| `fzf` | Fuzzy finder |
| `zoxide` | Smart cd (use `z`) |
| `lazygit` | Git TUI (`lg`) |
| `tldr` | Quick man pages |
| `gh` | GitHub CLI |

## Git Shortcuts
`g`=git `gs`=status `ga`=add `gc`=commit `gp`=push `gl`=pull `lg`=lazygit

## Navigation
`..` `...` `....` = cd up 1/2/3 levels
`z <dir>` = smart jump (zoxide)

## fzf
- `Ctrl-R` = history search (fzf in bash, fish's own in fish)
- `Ctrl-T` = fuzzy file picker
- `Alt-C` = fuzzy cd

## Tips
- `c` = clear, `h` = history, `q` = exit
- `please` = sudo
- `md` = mkdir -p, `rd` = rmdir
- `mkcd <dir>` = create a directory and enter it
- `extract <file>` = unpack any archive
- `cdsp` = Claude Code without permission prompts (Claude bundle)

## fish (LiteFish)
- Suggestions appear as you type: `→` accepts, `Alt-→` takes one word
- Shortcuts like `gs` expand to the full command as you type
