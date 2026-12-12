-- Space go: show git changes inline in the whole file (no split).
-- Removed lines appear in red where they were, changed words are highlighted.
return {
  {
    "lewis6991/gitsigns.nvim",
    keys = {
      {
        "<leader>go",
        function()
          local gs = require("gitsigns")
          local on = not require("gitsigns.config").config.linehl
          gs.toggle_linehl(on)
          gs.toggle_word_diff(on)
          gs.toggle_deleted(on)
          vim.notify("Inline diff " .. (on and "on" or "off"))
        end,
        desc = "Toggle inline diff (whole file)",
      },
    },
  },
}
