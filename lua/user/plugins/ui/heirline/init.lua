return {
  "rebelot/heirline.nvim",
  event = "BufEnter",
  config = function (_, opts)
    local setup_colors = require("user.plugins.ui.heirline.colors")
    local utils = require("heirline.utils")
    require("heirline").setup({
      opts = { 
        colors = setup_colors,
        disable_winbar_cb = function(args)
          local conditions = require("heirline.conditions")
          return conditions.buffer_matches({
            buftype = { "nofile", "prompt", "help", "quickfix", "terminal" },
            filetype = { "^git.*", "fugitive", "Trouble", "dashboard", "NvimTree", "neo%-tree", "Outline", "aerial" },
          }, args.buf)
        end,
      },
      statusline = require("user.plugins.ui.heirline.statusline"),
      winbar = require("user.plugins.ui.heirline.winbar"),
      tabline = require("user.plugins.ui.heirline.tabline"),
    })
    vim.api.nvim_create_augroup("Heirline", { clear = true} )
    vim.api.nvim_create_autocmd("ColorScheme", {
      callback = function ()
        utils.on_colorscheme(setup_colors)
      end,
      group = "Heirline"
    })
  end 
}
