return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        golangcilint = function()
          -- At a go.work root, nvim-lint can mistake module files for standalone scripts.
          local linter = vim.deepcopy(require("lint.linters.golangcilint"))
          local file = vim.api.nvim_buf_get_name(0)
          local module = vim.fs.root(0, "go.mod")
          linter.cwd = module or vim.fs.dirname(file)
          -- The final argument is the lint target. Include sibling files in the package.
          linter.args[#linter.args] = module and vim.fs.dirname(file) or file
          return linter
        end,
      },
    },
  },
}
