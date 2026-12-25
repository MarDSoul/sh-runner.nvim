# sh-runner.nvim

A lightweight Neovim plugin for running code blocks from `.norg`, `.md` files. Based on [nvim-neorg/neorg](https://github.com/nvim-neorg/neorg).

## The key concept

The plugin takes a code block under the cursor, creates a temporary file and calls `.sh` script (you have to create by your own) and passes the file as an argument.

## Prerequisites

You need to have installed:
- [nvim-neorg/tree-sitter-norg](https://github.com/nvim-neorg/tree-sitter-norg)
- [tree-sitter-grammars/tree-sitter-markdown](https://github.com/tree-sitter-grammars/tree-sitter-markdown)

## Installation

By [lazy.nvim](https://github.com/folke/lazy.nvim):
```lua
{ 
  'MarDSoul/sh-runner.nvim', 
  config = function()
    require('sh-runner').setup(
      -- filetypes = { 'norg', 'markdown' },
      -- keymap = '<leader>rs',
      -- prefix = 'run_',
    )
  end
}
```

## How to use

Notes:
- The script's name is `run_<attr>.sh` by default
- In the code block description you may use *space* for arguments, in the script's name - `_`
- The action key is `<leader>rs` by default
- Be sure that the scripts are in your `$PATH`
- Don't forget switching to `terminal` mode if you need interacting with running program

### Examples

#### Bash
In the `.norg` file:
```text
@code bash
echo "Hello world of Bash from norg"
echo "Test input (enter something):"
read input
echo "$input"
@end
```

In the `run_bash.sh` file:
```bash
#!/bin/bash

SRC="$1"
TMP_FILE="${SRC}.sh"
cp "$SRC" "$TMP_FILE"
chmod +x "$TMP_FILE"
exec "$TMP_FILE"
```

#### Pascal
In the `.norg` file:
```text
@code pascal
program TestRead;
var
    name: string;
begin
    writeln('Enter name:');
    readln(name);
    writeln('Name: ', name);
end.
@end
```

In the `run_pascal.sh` file:
```bash
#!/bin/bash
fpc "$1" && "$1"
```

In the `.md` file:
````text
```pascal al
program HelloWorld;
begin
    writeln('Hello, world!')
end.
```
````

In the `run_pascal_al.sh`:
```bash
#!/bin/bash

fpc -al "$1" && "$1"
```
