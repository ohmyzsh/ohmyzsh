# Unified Symfony plugin.
#
# This plugin provides completion and aliases for the Symfony console. It
# replaces the version-specific symfony2 and symfony6 plugins, which remain as
# compatibility loaders.

# Find the Symfony console command. Prefer bin/console, then app/console.
_symfony_console() {
  if [[ -f bin/console ]]; then
    print -r -- 'php bin/console'
  elif [[ -f app/console ]]; then
    print -r -- 'php app/console'
  else
    return 1
  fi
}

# Load the completion function from this plugin directory.
if (( ! ${fpath[(Ie)${0:A:h}]} )); then
  fpath+=("${0:A:h}")
fi
autoload -Uz _symfony

# Aliases
alias sf='`_symfony_console`'
alias sfcl='sf cache:clear'
alias sfsr='sf server:run -vvv'
alias sfcw='sf cache:warmup'
alias sfroute='sf debug:router'
alias sfcontainer='sf debug:container'
alias sfgb='sf generate:bundle'
alias sfgc='sf generate:controller'
alias sfgcom='sf generate:command'
alias sfge='sf doctrine:generate:entity'
alias sfsu='sf doctrine:schema:update'
alias sfdc='sf doctrine:database:create'
alias sfdev='sf --env=dev'
alias sfprod='sf --env=prod'

compdef _symfony console
compdef _symfony app/console
compdef _symfony bin/console
compdef _symfony sf sfcl sfsr sfcw sfroute sfcontainer sfgb sfgc sfgcom sfge sfsu sfdc sfdev sfprod