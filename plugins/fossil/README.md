## Fossil Plugin

This plugin adds completion support and prompt for fossil repositories.

To use it, add `fossil` to the plugins array in your .zshrc file:

```zsh
plugins=(... fossil)
``

This plugin provides a prompt function named `fossil_prompt_info` that
will display the current branch and if there are changes (dirty) or not (clean).

### Prompt segments

These variables control how the prompt function looks:

```
ZSH_THEME_FOSSIL_PROMPT_PREFIX="%{$fg_bold[blue]%}fossil:(%{$fg_bold[red]%}"
ZSH_THEME_FOSSIL_PROMPT_SUFFIX="%{$fg_bold[blue]%})"
ZSH_THEME_FOSSIL_PROMPT_DIRTY="%{$fg_bold[red]%}✖"
ZSH_THEME_FOSSIL_PROMPT_CLEAN="%{$fg_bold[green]%}✔"
```

You can override their values in your .zshrc file, anywhere after the
`source $ZSH/oh-my-zsh.sh` line.

### CONTRIBUTOR

- Jefferson González ([jgmdev](https://github.com/jgmdev))
