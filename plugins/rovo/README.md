# Rovo plugin

This plugin completes common [Rovo CLI][rovo] commands in Zsh.

Add `rovo` to the plugins array in your `.zshrc` file.

```zsh
plugins=(... rovo)
```

Type `rovo doc` and press Tab to complete `rovo doctor`. The plugin suggests
`config`, `doctor`, `mcp`, `run`, `serve`, and `upgrade` without running Rovo.

[rovo]: https://community.atlassian.com/forums/discussion/3315222
