-- Plain text instead of Nerd Font icons (works in any font, e.g. Termux).
local kinds = {}
for _, k in ipairs({
  "Array", "Boolean", "Class", "Codeium", "Color", "Control", "Collapsed", "Constant",
  "Constructor", "Copilot", "Enum", "EnumMember", "Event", "Field", "File", "Folder",
  "Function", "Interface", "Key", "Keyword", "Method", "Module", "Namespace", "Null",
  "Number", "Object", "Operator", "Package", "Property", "Reference", "Snippet", "String",
  "Struct", "Supermaven", "TabNine", "Text", "TypeParameter", "Unit", "Value", "Variable",
}) do
  kinds[k] = ""
end
kinds.Collapsed = "> "

return {
  -- LazyVim's own icon table (diagnostics, git, completion kinds, dap, ...)
  {
    "LazyVim/LazyVim",
    opts = {
      icons = {
        misc = { dots = "..." },
        ft = { octo = "", gh = "", ["markdown.gh"] = "" },
        dap = {
          Stopped = { "> ", "DiagnosticWarn", "DapStoppedLine" },
          Breakpoint = "B ",
          BreakpointCondition = "C ",
          BreakpointRejected = { "R ", "DiagnosticError" },
          LogPoint = "L ",
        },
        diagnostics = { Error = "E ", Warn = "W ", Hint = "H ", Info = "I " },
        git = { added = "+", modified = "~", removed = "-" },
        kinds = kinds,
      },
    },
  },

  -- File-type icons become plain letters
  { "nvim-mini/mini.icons", opts = { style = "ascii" } },

  {
    "folke/which-key.nvim",
    opts = {
      icons = {
        mappings = false,
        breadcrumb = ">>",
        separator = "->",
        group = "+",
        ellipsis = "...",
        keys = {
          Up = "<Up> ", Down = "<Down> ", Left = "<Left> ", Right = "<Right> ",
          C = "<C-", M = "<M-", D = "<D-", S = "<S-",
          CR = "<CR> ", Esc = "<Esc> ", NL = "<NL> ", BS = "<BS> ", Space = "<Space> ", Tab = "<Tab> ",
          ScrollWheelDown = "<ScrollDown> ", ScrollWheelUp = "<ScrollUp> ",
          F1 = "<F1>", F2 = "<F2>", F3 = "<F3>", F4 = "<F4>", F5 = "<F5>", F6 = "<F6>",
          F7 = "<F7>", F8 = "<F8>", F9 = "<F9>", F10 = "<F10>", F11 = "<F11>", F12 = "<F12>",
        },
      },
    },
  },

  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        show_buffer_icons = false,
        show_buffer_close_icons = false,
        show_close_icon = false,
        modified_icon = "+",
        left_trunc_marker = "<",
        right_trunc_marker = ">",
      },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options.icons_enabled = false
      opts.options.section_separators = ""
      opts.options.component_separators = "|"
      opts.sections.lualine_z = { function() return os.date("%R") end }
    end,
  },

  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      -- dashboard menu without icons
      local keys = vim.tbl_get(opts, "dashboard", "preset", "keys")
      for _, key in ipairs(keys or {}) do
        key.icon = ""
      end
      opts.notifier = vim.tbl_deep_extend("force", opts.notifier or {}, {
        icons = { error = "E ", warn = "W ", info = "I ", debug = "D ", trace = "T " },
      })
      opts.picker = vim.tbl_deep_extend("force", opts.picker or {}, {
        icons = {
          files = { enabled = false, dir = "", dir_open = "", file = "" },
          ui = { live = "live ", hidden = "h", ignored = "i", follow = "f", selected = "* ", unselected = "  " },
          git = {
            enabled = true, commit = "", staged = "S", added = "A", deleted = "D", ignored = "!",
            modified = "M", renamed = "R", unmerged = "U", untracked = "?",
          },
          diagnostics = { Error = "E ", Warn = "W ", Hint = "H ", Info = "I " },
          kinds = kinds,
        },
      })
    end,
  },

  {
    "folke/noice.nvim",
    opts = {
      cmdline = {
        format = {
          cmdline = { icon = ":" },
          search_down = { icon = "/" },
          search_up = { icon = "?" },
          filter = { icon = "$" },
          lua = { icon = "lua" },
          help = { icon = "help" },
          input = { icon = ">" },
        },
      },
    },
  },

  {
    "folke/trouble.nvim",
    opts = { icons = { folder_closed = "> ", folder_open = "v ", kinds = kinds } },
  },

  {
    "folke/todo-comments.nvim",
    opts = {
      keywords = {
        FIX = { icon = "! " }, TODO = { icon = "* " }, HACK = { icon = "# " }, WARN = { icon = "W " },
        PERF = { icon = "P " }, NOTE = { icon = "N " }, TEST = { icon = "T " },
      },
    },
  },
}
