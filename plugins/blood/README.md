# Blood completion for Oh My Zsh

This plugin adds command and option completion for the Blood CLI. Its verb,
nested-command, and option list was taken from `blood --help-all` in Blood
0.0.30.

## Install

Copy this directory to Oh My Zsh's custom plugin directory:

```zsh
mkdir -p "$ZSH_CUSTOM/plugins/blood"
cp blood.plugin.zsh "$ZSH_CUSTOM/plugins/blood/"
```

Then add `blood` to the existing `plugins=(...)` line in `~/.zshrc` and reload
the shell:

```zsh
source ~/.zshrc
```

The plugin supplies completion only; it expects the `blood` executable to be
on `PATH`. When Blood adds or renames commands, update the lists using
`blood --help-all`.
