require("user.config.options")
require("user.config.lazy")
if vim.fn.argc(-1) == 0 then
  vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    callback = function()
      require("user.config.autocmds")
      require("user.config.keymaps")
    end,
  })
else
  require("user.config.autocmds")
  require("user.config.keymaps")
end
