-- Type jk quickly to leave insert/visual/command/terminal mode (Esc works too).
-- To type the letters "jk", pause briefly between them.
return {
  {
    "max397574/better-escape.nvim",
    event = "InsertEnter",
    opts = {
      timeout = 200, -- ms allowed between j and k
      default_mappings = false,
      mappings = {
        i = { j = { k = "<Esc>" } }, -- insert mode
        c = { j = { k = "<C-c>" } }, -- command line
        t = { j = { k = "<C-\\><C-n>" } }, -- terminal
        v = { j = { k = "<Esc>" } }, -- visual mode
      },
    },
  },
}
