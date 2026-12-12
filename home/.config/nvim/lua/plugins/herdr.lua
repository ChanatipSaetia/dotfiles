-- Tell herdr agents about code (works when nvim runs inside a herdr pane).
-- Keys: <leader>ac comment, al list, as paste to agent, aS paste + submit, ai insert file:line
return {
  { "ChmaraX/herdr-nvim", event = "VeryLazy", opts = {} },
}
