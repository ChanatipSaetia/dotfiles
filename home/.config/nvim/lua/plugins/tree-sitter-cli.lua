-- nvim-treesitter needs a recent tree-sitter CLI to build parsers; distro
-- packages (e.g. Ubuntu's 0.20) are too old. Mason installs one for nvim only.
return {
  { "mason-org/mason.nvim", opts = { ensure_installed = { "tree-sitter-cli" } } },
}
