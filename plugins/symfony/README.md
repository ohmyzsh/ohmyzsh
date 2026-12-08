# Symfony

This plugin provides completion and aliases for the [Symfony](https://symfony.com/) console. It
replaces the `symfony2` and `symfony6` plugins.

To use it add `symfony` to the plugins array in your zshrc file:

```zsh
plugins=(... symfony)
```

## Aliases

| Alias         | Command                       | Description                   |
| ------------- | ----------------------------- | ----------------------------- |
| `sf`          | auto-detected console         | Start the Symfony console     |
| `sfcl`        | `sf cache:clear`              | Clear the cache               |
| `sfsr`        | `sf server:run -vvv`          | Run the dev server            |
| `sfcw`        | `sf cache:warmup`             | Use the Bundles warmer        |
| `sfroute`     | `sf debug:router`             | Show the different routes     |
| `sfcontainer` | `sf debug:container`          | List the different services   |
| `sfgb`        | `sf generate:bundle`          | Generate a bundle             |
| `sfgc`        | `sf generate:controller`      | Generate a controller         |
| `sfgcom`      | `sf generate:command`         | Generate a command            |
| `sfge`        | `sf doctrine:generate:entity` | Generate an entity            |
| `sfsu`        | `sf doctrine:schema:update`   | Update the schema in Database |
| `sfdc`        | `sf doctrine:database:create` | Create the Database           |
| `sfdev`       | `sf --env=dev`                | Update environment to `dev`   |
| `sfprod`      | `sf --env=prod`               | Update environment to `prod`  |

The console is found as `bin/console`, then `app/console`, in the current directory.

## Completion

The plugin completes `bin/console`, `app/console`, `console` and the aliases above.

- Command names are read from `list --raw --no-ansi`, only while completing the command name.
  If the console is missing, fails or prints nothing, a built-in list of common commands is used.
- Arguments use file completion. The console is not run, so the application is not booted.

## Migration

`symfony2` and `symfony6` are deprecated compatibility loaders. Replace them with `symfony`
in your `plugins=(...)` line. The aliases above are now provided by `symfony`.