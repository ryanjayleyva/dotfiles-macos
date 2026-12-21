# dotfiles-macos

![Dotfiles Preview](assets/dotfiles-preview.png)

Personal macOS dotfiles managed with
[GNU Stow](https://www.gnu.org/software/stow/).

## Guides

- [The Zsh Configuration I Can Reason About](https://rjleyva.com/posts/zsh/the-zsh-configuration-i-can-reason-about/)
- [Forty-Eight Lines of WezTerm Configuration](https://rjleyva.com/posts/wezterm/forty-eight-lines-of-wezterm-configuration/)
- [Restructuring My Tmux Configuration by Reason for Change](https://rjleyva.com/posts/tmux/restructuring-my-tmux-configuration-by-reason-for-change/)
- [Setting Up herdr for Agentic Development](https://rjleyva.com/posts/herdr/setting-up-herdr-for-agentic-development/)
- [Setup Neovim from Scratch with Native vim.pack and LSP](https://rjleyva.com/posts/neovim/setup-neovim-from-scratch-with-native-vim-pack-and-lsp/)

## Credits

This config is mostly glue around these projects. Thanks to their authors and
contributors.

### Dotfiles

- [GNU Stow](https://www.gnu.org/software/stow/)
- [Homebrew](https://brew.sh)
- [mise](https://mise.jdx.dev)
- [uv](https://docs.astral.sh/uv/)

### Shell

- [Powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) and
  [zsh-syntax-highlighting](
    https://github.com/zsh-users/zsh-syntax-highlighting)
- [zoxide](https://github.com/ajeetdsouza/zoxide)
- [eza](https://github.com/eza-community/eza)

### Terminal

- [WezTerm](https://wezterm.org/)
- [Rex](https://www.superlogical.com/rex/docs/automate/cli)
- [tmux](https://github.com/tmux/tmux)
- [herdr](https://herdr.dev)

### File manager

- [Yazi](https://github.com/sxyazi/yazi)

### Window management

- [yabai](https://github.com/asmvik/yabai)
- [skhd](https://github.com/asmvik/skhd)

### Coding agent

- [pi](https://pi.dev)

### Git and security

- [GitHub CLI](https://cli.github.com)
- [delta](https://github.com/dandavison/delta)
- [gitleaks](https://github.com/gitleaks/gitleaks)
- [pre-commit](https://pre-commit.com)

### CLI utilities

- [bat](https://github.com/sharkdp/bat)
- [fd](https://github.com/sharkdp/fd)
- [ripgrep](https://github.com/BurntSushi/ripgrep)
- [fzf](https://github.com/junegunn/fzf)
- [jq](https://github.com/jqlang/jq) and [yq](https://github.com/mikefarah/yq)
- [fastfetch](https://github.com/fastfetch-cli/fastfetch)

### Containers

- [Colima](https://github.com/abiosoft/colima)
- [Docker](https://www.docker.com)

### Fonts and firmware

- [Nerd Fonts](https://www.nerdfonts.com)
- [QMK](https://qmk.fm)

### Editor

- [Neovim](https://github.com/neovim/neovim)

### Tooling

- [mason.nvim](https://github.com/mason-org/mason.nvim) and
  [mason-tool-installer.nvim](
    https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim)
- [conform.nvim](https://github.com/stevearc/conform.nvim)
- [schemastore.nvim](https://github.com/b0o/schemastore.nvim)
- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)

### Editing

- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter),
  [nvim-treesitter-context](
    https://github.com/nvim-treesitter/nvim-treesitter-context)
  and
  [nvim-treesitter-textobjects](
    https://github.com/nvim-treesitter/nvim-treesitter-textobjects)
- [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) with
  [cmp-nvim-lsp](https://github.com/hrsh7th/cmp-nvim-lsp),
  [cmp-path](https://github.com/hrsh7th/cmp-path),
  [cmp-buffer](https://github.com/hrsh7th/cmp-buffer) and
  [cmp_luasnip](https://github.com/saadparwaiz1/cmp_luasnip)
- [LuaSnip](https://github.com/L3MON4D3/LuaSnip) and
  [friendly-snippets](https://github.com/rafamadriz/friendly-snippets)
- [nvim-surround](https://github.com/kylechui/nvim-surround)
- [nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag)
- [mini.pairs](https://github.com/nvim-mini/mini.pairs)
- [refactoring.nvim](https://github.com/ThePrimeagen/refactoring.nvim) and
  [async.nvim](https://github.com/lewis6991/async.nvim)

### Navigation

- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) and
  [telescope-fzf-native.nvim](
    https://github.com/nvim-telescope/telescope-fzf-native.nvim)
- [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator)

### Git

- [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)

### Debugging and tests

- [nvim-dap](https://github.com/mfussenegger/nvim-dap),
  [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui),
  [nvim-dap-virtual-text](
    https://github.com/theHamsta/nvim-dap-virtual-text) and
  [nvim-nio](https://github.com/nvim-neotest/nvim-nio)
- [neotest](https://github.com/nvim-neotest/neotest) with
  [neotest-vitest](https://github.com/marilari88/neotest-vitest),
  [neotest-playwright](https://github.com/thenbe/neotest-playwright) and
  [neotest-golang](https://github.com/fredrikaverpil/neotest-golang)
- [rustaceanvim](https://github.com/mrcjkb/rustaceanvim)

### HTTP and databases

- [nvim-http-client](https://github.com/heilgar/nvim-http-client)
- [vim-dadbod](https://github.com/tpope/vim-dadbod),
  [vim-dadbod-ui](https://github.com/kristijanhusak/vim-dadbod-ui) and
  [vim-dadbod-completion](
    https://github.com/kristijanhusak/vim-dadbod-completion)
