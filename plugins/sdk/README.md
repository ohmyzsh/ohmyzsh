# sdk

Plugin for SDKMAN, a tool for managing parallel versions of multiple Software Development Kits on most Unix based systems.
Loads SDKMAN in your shell, so you don't need SDKMAN's own init lines in your zshrc.

To use it, add `sdk` to your plugins array in your zshrc file:

```zsh
plugins=(... sdk)
```

## Initialization

The plugin sources `$SDKMAN_DIR/bin/sdkman-init.sh`, looking for SDKMAN in this order:

1. `$SDKMAN_DIR`, if you set it before Oh My Zsh is loaded.
2. `~/.sdkman`, where the SDKMAN installer puts it.
3. `$(brew --prefix)/opt/sdkman-cli/libexec`, if you installed the
   `sdkman-cli` formula from the [SDKMAN Homebrew tap](https://github.com/sdkman/homebrew-tap).

If SDKMAN is not found, the plugin does nothing. If SDKMAN is already loaded when the plugin runs, the plugin
leaves it alone.

The SDKMAN installer adds these lines at the end of your zshrc. With this plugin you can remove them, so SDKMAN
isn't loaded twice:

```zsh
#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
```

## Completion

Completion for the `sdk` command comes from SDKMAN itself. It is loaded when `sdkman_auto_complete=true` is set in
`$SDKMAN_DIR/etc/config`, which the SDKMAN installer does by default.

## Requirements

* [SDKMAN](https://sdkman.io/)
