# envmgr plugin

Integration for [envmgr](https://github.com/andradev-io/environment-manager), a CLI that switches
named profiles of environment variables (`local`, `dev`, ...) in the current shell.

The plugin adds completion for `envmgr` and a prompt function showing the active profile. Optionally
it can show the segment on the right prompt, follow the machine-wide profile selection and add aliases.

To use it, add `envmgr` to the plugins array in your zshrc file:

```zsh
plugins=(... envmgr)
```

[Install envmgr](https://github.com/andradev-io/environment-manager#readme) first. Without it, the
plugin does nothing and `envmgr_prompt_info` still works.

## Prompt

`envmgr_prompt_info` prints, for example, `envmgr:dev cfg:team`:

- `envmgr:<profile>`: the profile active in this shell.
- `cfg:<server>`: the current [config server](https://github.com/andradev-io/environment-manager#readme),
  `cfg:env-url` when it comes from `$ENVMGR_CONFIG_URL`. It is red and ends with `!` when you have
  write access.

It prints nothing when there is neither. Only names are shown, never values, URLs or keys, and no
program is started to draw it.

Add it to your prompt after Oh My Zsh is sourced:

```zsh
RPROMPT='$(envmgr_prompt_info)'
```

The text around the segment can be set with these variables, both empty by default:

```zsh
ZSH_THEME_ENVMGR_PROMPT_PREFIX="["
ZSH_THEME_ENVMGR_PROMPT_SUFFIX="]"
```

## Settings

All settings are off by default. Set them **before** Oh My Zsh is sourced.

```zsh
# Show the segment on the right prompt, keeping what your theme puts there
zstyle ':omz:plugins:envmgr' rprompt yes

# Follow the profile selected with `envmgr select` or the tray icon. Runs `envmgr hook zsh`
# when the shell starts; after that envmgr runs at the first prompt and when the selected or
# active profile changes, not on every prompt
zstyle ':omz:plugins:envmgr' hook yes

# Add the aliases below
zstyle ':omz:plugins:envmgr' aliases yes
```

## Aliases

Only with the `aliases` setting:

| Alias | Command             | Description                                |
| ----- | ------------------- | ------------------------------------------ |
| `em`  | `envmgr`            | Run envmgr                                 |
| `emu` | `envmgr use`        | Activate a profile in the current shell    |
| `emd` | `envmgr deactivate` | Restore the values from before the profile |

`emu` and `emd` are functions: they evaluate the shell code envmgr prints, which running
`envmgr use` alone cannot do.

## Completion

The completion script comes from `envmgr completion zsh` and is cached in
`$ZSH_CACHE_DIR/completions`. It is generated again when the `envmgr` binary is newer than the
cached file.
