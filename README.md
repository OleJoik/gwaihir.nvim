# Gwaihir.nvim

When all seems lost, Gwaihir comes to carry your code out of the fire.

## Installation

```lua
vim.pack.add({ "https://github.com/OleJoik/gwaihir.nvim" })
require("gwaihir").setup({})
```

## Running tests

The tests use `nvspec`. Follow the installation instructions in the
[nvspec repository](https://github.com/OleJoik/nvspec), then run this from the
root of your Gwaihir checkout:

```sh
nvspec .
```

### Watch tests on Ubuntu

With `nvspec` installed, run these commands from this directory:

```sh
sudo apt install entr
find . -type f -name '*.lua' | entr sh -c 'printf "\n"; exec nvspec .'
```

This prints a single newline before the initial run and each rerun without
clearing the terminal. Restart the watcher after adding a Lua file so it
picks up the new file.
