# ansible plugin

The `ansible plugin` adds several aliases for
useful [ansible](https://docs.ansible.com/ansible/latest/index.html) commands and [aliases](#aliases).

To use it, add `ansible` to the plugins array of your zshrc file:

```
plugins=(... ansible)
```

## Aliases

| Command                                    | Description                                             |
| :----------------------------------------- | :------------------------------------------------------ |
| `ansible-role-init <role name>` / `arinit` | Creates the Ansible Role as per Ansible Galaxy standard |
| `ansible-version` / `aver`                 | Show the version on ansible installed in this host      |
| `a`                                        | command `ansible`                                       |
| `acon`                                     | command `ansible-console`                               |
| `aconf`                                    | command `ansible-config`                                |
| `adoc`                                     | command `ansible-doc`                                   |
| `agal`                                     | command `ansible-galaxy`                                |
| `ainv`                                     | command `ansible-inventory`                             |
| `aplb`, `aplaybook`                        | command `ansible-playbook`                              |
| `apull`                                    | command `ansible-pull`                                  |
| `ates`                                     | command `ansible-test`                                  |
| `aval`                                     | command `ansible-vault`                                 |

## Maintainer

### [Deepankumar](https://github.com/deepan10)

[https://github.com/deepan10/oh-my-zsh/tree/features/ansible-plugin](https://github.com/deepan10/oh-my-zsh/tree/features/ansible-plugin)

### [PascalKont](https://github.com/PascalKont)
