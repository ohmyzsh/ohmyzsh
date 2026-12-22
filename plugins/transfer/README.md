# `transfer` plugin

[`transfer.sh`](https://transfer.sh) is an easy to use file sharing service from the command line

To use it, add `transfer` to the plugins array in your zshrc file:

```zsh
plugins=(... transfer)
```

## Usage

- Transfer a file: `transfer file.txt`.

- Transfer a whole directory (it will be automatically compressed): `transfer dir`.

### Encryption / Decryption

- Encrypt and upload a file with symmetric cipher and create ASCII armored output:

  ```zsh
  transfer file -ca
  ```

- Encrypt and upload directory with symmetric cipher and gpg output:

  ```zsh
  transfer directory -ca
  ```

- Decrypt file:

  ```zsh
  gpg --decrypt file.gpg
  ```

- Decrypt directory:

  ```zsh
  gpg --decrypt your_archive.tar.gz.gpg | tar xz
  ```
