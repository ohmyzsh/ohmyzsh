# atomcode plugin

This plugin adds completion for [AtomCode](https://github.com/atomgit-atomcode/atomcode), an open-source
coding agent for the terminal.

To use it, add `atomcode` to the plugins array in your zshrc file:

```zsh
plugins=(... atomcode)
```

The completion script comes from `atomcode completion zsh`. The plugin refreshes it in the background each time
a shell starts, so it follows the version of AtomCode you have installed.
This needs AtomCode 5.0.3 or later.

## Usage

```zsh
atomcode <TAB>       # subcommands
atomcode mcp <TAB>   # subcommands of a subcommand
atomcode --<TAB>     # options
```
