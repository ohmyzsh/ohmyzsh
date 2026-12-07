# Functions
function ansible-version() {
    ansible --version
}

function ansible-role-init() {
    if [[ -n "$1" ]]; then
        echo "Ansible Role : $1 Creating...."
        ansible-galaxy init "$1"
        tree "$1"
    else
        echo "Usage : ansible-role-init <role name>"
        echo "Example : ansible-role-init role1"
    fi
}

# Alias
alias arinit='ansible-role-init'
alias aver='ansible-version'

alias a='ansible '
alias acon='ansible-console '
alias aconf='ansible-config '
alias adoc='ansible-doc '
alias agal='ansible-galaxy '
alias ainv='ansible-inventory '
alias aplaybook='ansible-playbook ' # this long version of the playbook alias is kept for backwards compatibility
alias aplb='ansible-playbook ' # cannot use aplay because of collision with 'aplay' command for playing audio files
alias apull='ansible-pull '
alias ates='ansible-test '
alias aval='ansible-vault '
