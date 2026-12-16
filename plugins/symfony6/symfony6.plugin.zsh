print -Pru2 -- \
  '%F{yellow}[oh-my-zsh] The %Bsymfony6%b plugin is deprecated.' \
  'Use %Bsymfony%b instead.%f'

source "${0:A:h:h}/symfony/symfony.plugin.zsh"