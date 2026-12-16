-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.root_spec = { { ".git" }, "lsp", "cwd" }
vim.g.lazyvim_python_lsp = "ty"

-- Find rustup when Neovim starts outside a project shell.
local cargo_bin = vim.fs.joinpath(vim.env.CARGO_HOME or vim.fn.expand("~/.cargo"), "bin")
if vim.fn.executable("rust-analyzer") == 0 and vim.fn.executable(cargo_bin .. "/rust-analyzer") == 1 then
  vim.env.PATH = vim.env.PATH .. ":" .. cargo_bin
end
