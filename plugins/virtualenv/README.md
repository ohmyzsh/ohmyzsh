# virtualenv

The plugin displays information of the created virtual container and allows background theming.

To use it, add `virtualenv` to the plugins array of your zshrc file:
```
plugins=(... virtualenv)
```

The plugin creates a `virtualenv_prompt_info` function that you can use in your theme, which displays
the name of the current virtual environment (`$VIRTUAL_ENV_PROMPT`, or the basename of `$VIRTUAL_ENV`).
It uses the following variables to control how that is shown:

- `ZSH_THEME_VIRTUALENV_PREFIX`: sets the prefix of the VIRTUAL_ENV. Defaults to `[`.

- `ZSH_THEME_VIRTUALENV_SUFFIX`: sets the suffix of the VIRTUAL_ENV. Defaults to `]`.

- `ZSH_THEME_VIRTUALENV_ICON`: icon shown before the name of the virtual environment. Empty by default.

- `ZSH_THEME_VIRTUALENV_SHOW_VERSION`: set to `true` to show the Python version of the virtual
  environment, e.g. `[venv 3.13.1]`. Free-threaded builds with the GIL disabled get a `t` suffix,
  e.g. `[venv 3.13.1t]`. Defaults to `false`.

- `ZSH_THEME_VIRTUALENV_CHECK_EVERY_PROMPT`: the Python version is looked up when a virtual
  environment is activated, switched or recreated (detected through `pyvenv.cfg`), and cached
  otherwise. Set to `true` to look it up at every prompt instead, e.g. if you upgrade Python
  in place. Defaults to `false`.

- `ZSH_THEME_VIRTUALENV_SHOW_ERRORS`: set to `true` to show a warning if `python` is not found,
  or if it doesn't belong to the active virtual environment, e.g. `[venv: python not found]`.
  Defaults to `false`.

- `ZSH_THEME_VIRTUALENV_AUTO_PROMPT`: set to `true` to add the virtual environment info to the
  start of your prompt automatically, for themes that don't use `virtualenv_prompt_info`.
  Don't enable it if your theme already uses `virtualenv_prompt_info`. Defaults to `false`.

Example:

```zsh
ZSH_THEME_VIRTUALENV_PREFIX="("
ZSH_THEME_VIRTUALENV_SUFFIX=")"
ZSH_THEME_VIRTUALENV_ICON="🐍"
ZSH_THEME_VIRTUALENV_SHOW_VERSION=true
ZSH_THEME_VIRTUALENV_AUTO_PROMPT=true
```

This shows `(🐍 venv 3.13.1) ` before your prompt when a virtual environment is active.
