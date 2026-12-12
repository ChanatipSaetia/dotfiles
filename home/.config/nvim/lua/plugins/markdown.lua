return {
  -- Markdown Preview in browser with Mermaid support
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    build = function()
      vim.fn["mkdp#util#install"]()
    end,
    ft = { "markdown" },
    keys = {
      {
        "<leader>cp",
        ft = "markdown",
        "<cmd>MarkdownPreviewToggle<cr>",
        desc = "Markdown Preview (Browser)",
      },
    },
    config = function()
      vim.g.mkdp_auto_close = 1
      vim.g.mkdp_theme = "dark"
      vim.g.mkdp_preview_options = {
        mkit = {},
        katex = {},
        uml = {},
        maid = {},
        disable_sync_scroll = 0,
        sync_scroll_type = "middle",
        hide_yaml_meta = 1,
        sequence_diagrams = {},
        flowchart_diagrams = {},
        content_editable = false,
        disable_filename = 0,
        toc = {},
      }
    end,
  },

  -- Render Markdown inside Neovim buffers with Mermaid & LaTeX support
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      file_types = { "markdown", "norg", "rmd", "org" },
      code = {
        sign = false,
        language_icon = false,
        width = "block",
        right_pad = 1,
      },
      heading = {
        enabled = true,
        sign = false,
        icons = {},
      },
      -- no Nerd Font glyphs
      bullet = { icons = { "-", "*", "+" } },
      checkbox = {
        unchecked = { icon = "[ ] " },
        checked = { icon = "[x] " },
      },
    },
    ft = { "markdown", "norg", "rmd", "org" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    keys = {
      {
        "<leader>um",
        "<cmd>RenderMarkdown toggle<cr>",
        desc = "Toggle Render Markdown (In-buffer)",
      },
    },
  },

  -- Mermaid CLI integration and diagram generator & previewer
  {
    "kevalin/mermaid.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    ft = { "markdown", "mermaid" },
    opts = {},
    keys = {
      {
        "<leader>mp",
        "<cmd>MermaidPreview<cr>",
        desc = "Mermaid Preview",
      },
      {
        "<leader>mg",
        "<cmd>MermaidGenerate<cr>",
        desc = "Mermaid Generate",
      },
    },
  },
}
