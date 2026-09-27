------------------------------------------------------------
-- Leader (must be set before plugins load)
--
vim.g.mapleader = ","

------------------------------------------------------------
-- Bootstrap lazy.nvim
--
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

------------------------------------------------------------
-- Plugins
--
require("lazy").setup({
  { "junegunn/fzf", build = "./install --bin" },
  "junegunn/fzf.vim",
  { "nelstrom/vim-textobj-rubyblock", dependencies = { "kana/vim-textobj-user" } },
  "noprompt/vim-yardoc",
  "scrooloose/nerdtree",
  "tpope/vim-rails",
  "tpope/vim-git",

  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "ruby", "embedded_template", "javascript", "typescript", "tsx",
        "json", "yaml", "html", "css", "bash",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args) pcall(vim.treesitter.start, args.buf) end,
      })
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = {
        theme = "auto",
        section_separators = { left = "◣ ", right = "◀" },
        component_separators = { left = " ", right = "|" },
      },
    },
  },
}, {
  install = { colorscheme = { "trillium" } },
  change_detection = { notify = false },
})

------------------------------------------------------------
-- Options
--
local o = vim.opt

o.showmode = false
o.hidden = true
o.hlsearch = true
o.incsearch = true
o.ignorecase = true
o.smartcase = true
o.startofline = false
o.ruler = true
o.laststatus = 2
o.confirm = true
o.visualbell = true
o.cmdheight = 2

o.number = true
o.relativenumber = true
o.numberwidth = 1

o.timeout = false
o.ttimeout = true
o.ttimeoutlen = 200

o.shiftwidth = 2
o.softtabstop = 2
o.expandtab = true
o.tabstop = 2

o.winwidth = 84
o.winheight = 999 -- before winminheight: winheight may never be smaller
o.winminheight = 5
o.splitbelow = true
o.splitright = true

-- Swap and undo live in nvim's state dir (not ~/.vim: undo formats differ)
o.undofile = true
o.autoread = true

o.list = true
o.listchars = { tab = "»»", trail = "·", nbsp = "~" }
o.wildignore = { "*.o", "*.obj", "*.bak", "*.exe", "*.pyc", "*.DS_Store", "*.db" }

-- clipboard intentionally left unset: vim registers and the system clipboard
-- stay separate. Use <Leader>p / <Leader>cp to cross over.

------------------------------------------------------------
-- Colors
--
-- cterm-only, no termguicolors: colors come from whichever Ghostty theme is
-- active (Trillium Dark / Trillium Light). nvim enables termguicolors on its
-- own when the terminal supports it, so turn it off explicitly.
-- background is auto-detected by nvim.
o.termguicolors = false
vim.cmd.colorscheme("trillium")

-- Highlight the 120th character to identify long lines
vim.api.nvim_set_hl(0, "ColorColumn", { ctermbg = "blue" })
vim.fn.matchadd("ColorColumn", [[\%120v]], 100)

------------------------------------------------------------
-- Autocommands
--
-- Automatically remove trailing whitespace on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*",
  command = [[%s/\s\+$//e]],
})

-- Pick up edits made outside nvim (agents, git): autoread alone never checks
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  command = "checktime",
})

-- Returning to the lazygit tab puts keys straight back into lazygit
vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
  pattern = "term://*lazygit",
  command = "startinsert",
})

-- Close the lazygit tab (<Leader>g) when lazygit quits cleanly
vim.api.nvim_create_autocmd("TermClose", {
  pattern = "term://*lazygit",
  callback = function(args)
    if vim.v.event.status == 0 then vim.api.nvim_buf_delete(args.buf, { force = true }) end
  end,
})

------------------------------------------------------------
-- Leader mappings
--
local map = vim.keymap.set
local nvo = { "n", "v", "o" }

vim.g.vimrubocop_config = "./.rubocop.yml"

map(nvo, "<Leader>bi", ":! bundle install<CR><CR>")
map(nvo, "<Leader>i", "mmgg=G`m<CR>")
map(nvo, "<Leader>mk", ":!mkdir -p %:p:h<CR><CR>")
map(nvo, "<Leader>o", ":!open .<CR><CR>")
map(nvo, "<Leader>p", ":r !pbpaste<CR>")
map(nvo, "<Leader>cp", ":%y+<CR>")
map(nvo, "<Leader>re", ":w<CR>:!touch ./tmp/restart.txt<CR><CR>")
map(nvo, "<Leader>sp", ":setlocal spell! spelllang=en_us<CR>")

-- lazygit as a "home" tab: jump to it if it's already open, otherwise open it
map("n", "<Leader>g", function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)):match("^term://.*lazygit$") then
      return vim.api.nvim_set_current_win(win)
    end
  end
  vim.cmd("tabnew | terminal lazygit")
  vim.cmd.startinsert()
end)

map(nvo, "<Leader>ls", ":ls<CR>")
map(nvo, "<Leader>b", ":b ")
map(nvo, "<Leader>bn", ":bn<CR>")
map(nvo, "<Leader>bp", ":bp<CR>")

-- Leaders for editing: Open Tab, Split, Vert Split
map(nvo, "<Leader>e", ":tabe ./")
map(nvo, "<Leader>he", ":sp ./")
map(nvo, "<Leader>ve", ":vsp ./")

------------------------------------------------------------
-- Mappings
--
-- Easier split navigation
map("n", "<C-J>", "<C-W><C-J>")
map("n", "<C-K>", "<C-W><C-K>")
map("n", "<C-L>", "<C-W><C-L>")
map("n", "<C-H>", "<C-W><C-H>")

-- Remap jk to leave insert mode
map("i", "jk", "<Esc>")

-- Clear last search highlight
map("n", "<Space>", ":noh<CR>")

-- Control S to save
map(nvo, "<C-s>", "<Esc>:w<CR>")
map("i", "<C-s>", "<Esc>:w<CR>")
map("n", "<C-p>", ":GFiles<CR>")
map("i", "<C-p>", "<Esc>:GFiles<CR>")

-- Remap Semicolon to Colon
map("n", ";", ":")
