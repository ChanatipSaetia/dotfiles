-- Review-focused Neovim: browse folders + diff view.
-- Plain text only (no Nerd Font icons) and touch-friendly for Termux over SSH.
-- Plugins are managed by the built-in vim.pack (Neovim 0.12+); versions pinned in nvim-pack-lock.json.

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.loaded_netrw = 1 -- nvim-tree replaces netrw
vim.g.loaded_netrwPlugin = 1

-- Bundled treesitter parsers (markdown, lua, vimdoc, ...): some installs keep
-- them next to the real binary (e.g. /usr/local/nvim-linux-x86_64/lib/nvim)
-- where the runtimepath doesn't look. Add that dir when it exists.
do
  local libdir = vim.fn.fnamemodify(vim.fn.resolve(vim.v.progpath), ":h:h") .. "/lib/nvim"
  if vim.fn.isdirectory(libdir .. "/parser") == 1 then
    vim.opt.runtimepath:append(libdir)
  end
end

-- Options --------------------------------------------------------------------
local o = vim.o
o.number = true
o.signcolumn = "yes"
o.termguicolors = true
o.splitright = true
o.splitbelow = true
o.ignorecase = true
o.smartcase = true
o.undofile = true
o.updatetime = 300
o.scrolloff = 4

-- Touch / mouse: tap moves cursor and switches windows, swipe scrolls,
-- double-tap opens in the tree and in the diff file list.
o.mouse = "a"
o.mousescroll = "ver:3,hor:6"

-- Agents edit files behind our back: reload them automatically.
o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  command = "silent! checktime",
})

-- Plugins ----------------------------------------------------------------------
vim.pack.add({
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  "https://github.com/nvim-tree/nvim-tree.lua",
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/ChmaraX/herdr-nvim",
}, { confirm = false })

-- Theme
require("catppuccin").setup({
  flavour = "frappe",
  integrations = { nvimtree = true, gitsigns = true, fzf = true },
})
vim.cmd.colorscheme("catppuccin-frappe")

-- Folder browser (double-tap a row to open a file / expand a folder)
require("nvim-tree").setup({
  view = { width = 32 },
  update_focused_file = { enable = true },
  renderer = {
    group_empty = true,
    icons = {
      show = { file = false, folder = false, folder_arrow = true, git = true },
      glyphs = {
        bookmark = "*",
        modified = "+",
        folder = { arrow_closed = ">", arrow_open = "v" },
        git = {
          unstaged = "M", staged = "S", unmerged = "U", renamed = "R",
          untracked = "?", deleted = "D", ignored = "!",
        },
      },
    },
  },
})

-- Diff view (live refresh while agents write; double-tap a file in its list)
require("codediff").setup({
  explorer = {
    view_mode = "tree",
    icons = { folder_closed = ">", folder_open = "v" },
  },
})

-- Changed-line markers in the margin, hunk stage/reset
require("gitsigns").setup({
  signs = {
    add = { text = "+" }, change = { text = "~" }, delete = { text = "_" },
    topdelete = { text = "-" }, changedelete = { text = "~" }, untracked = { text = "?" },
  },
})

-- Fuzzy finder without file icons
require("fzf-lua").setup({
  defaults = { file_icons = false, git_icons = false },
})

-- Tell herdr agents about code (works when nvim runs inside a herdr pane).
-- Default keys (<leader>a…):
--   ac comment line/selection   al list comments
--   as paste comments to agent  aS paste + submit
--   ai insert file:line reference at the agent's cursor
require("herdr-nvim").setup({})

-- Keymaps ----------------------------------------------------------------------
local map = vim.keymap.set
local gs = require("gitsigns")

-- Folders
map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle folder tree" })
map("n", "<leader>E", "<cmd>NvimTreeFindFile<cr>", { desc = "Show current file in tree" })

-- Diff
map("n", "<leader>d", "<cmd>CodeDiff<cr>", { desc = "Diff: uncommitted changes" })
map("n", "<leader>D", "<cmd>CodeDiff main...<cr>", { desc = "Diff: branch vs main" })
map("n", "<leader>l", "<cmd>CodeDiff history<cr>", { desc = "Diff: commit history (log)" })

-- Hunks (in normal files)
map("n", "]h", function() gs.nav_hunk("next") end, { desc = "Next hunk" })
map("n", "[h", function() gs.nav_hunk("prev") end, { desc = "Prev hunk" })
map("n", "<leader>hs", gs.stage_hunk, { desc = "Stage hunk" })
map("n", "<leader>hr", gs.reset_hunk, { desc = "Reset hunk" })
map("n", "<leader>hp", gs.preview_hunk, { desc = "Preview hunk" })

-- Find
map("n", "<leader>ff", "<cmd>FzfLua files<cr>", { desc = "Find file" })
map("n", "<leader>fg", "<cmd>FzfLua live_grep<cr>", { desc = "Grep" })
map("n", "<leader>fb", "<cmd>FzfLua buffers<cr>", { desc = "Buffers" })

-- Markdown preview: render the current file with glow in a floating window.
-- Swipe/j/k to scroll, q to close.
map("n", "<leader>m", function()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or vim.fn.executable("glow") == 0 then
    vim.notify("Markdown preview needs a saved file and `glow` on PATH", vim.log.levels.WARN)
    return
  end
  if vim.bo.modified then vim.cmd("silent write") end
  local w = math.floor(vim.o.columns * 0.9)
  local h = math.floor(vim.o.lines * 0.85)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_open_win(buf, true, {
    relative = "editor", width = w, height = h, style = "minimal", border = "rounded",
    row = math.floor((vim.o.lines - h) / 2), col = math.floor((vim.o.columns - w) / 2),
    title = " " .. vim.fn.fnamemodify(file, ":t") .. " ", title_pos = "center",
  })
  vim.fn.jobstart({ "glow", "-t", "-s", "dark", "-w", tostring(w - 4), file }, {
    term = true,
    on_exit = function() if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_delete(buf, { force = true }) end end,
  })
  vim.cmd("startinsert")
end, { desc = "Markdown preview (glow)" })

-- Quality of life
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Close window" })
