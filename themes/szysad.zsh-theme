# Theme with full path names and hostname
# Handy if you work on different servers all the time;
setopt prompt_subst
PS1='$(shrink_path -f -3)'


#PROMPT='%{$fg[cyan]%}%n%{$reset_color%}@%{$fg[yellow]%}%M:%{$fg[green]%}%/%{$reset_color%}$(git_prompt_info) %(!.#.$) '
PROMPT='%{$fg[cyan]%}%n%{$reset_color%}@%{$fg[yellow]%}%M:%{$fg[green]%}$(shrink_path -f)%{$reset_color%}$(git_prompt_info) %(!.#.$) '


ZSH_THEME_GIT_PROMPT_PREFIX=" %{$fg[cyan]%}git:("
ZSH_THEME_GIT_PROMPT_SUFFIX=")%{$reset_color%}"
