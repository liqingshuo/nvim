return {
  "goolord/alpha-nvim",
  event = "VimEnter",
  opts = function()
    local dashboard = require "alpha.themes.dashboard"
    dashboard.section.header.val = {
      " █████  ███████ ████████ ██████   ██████",
      "██   ██ ██         ██    ██   ██ ██    ██",
      "███████ ███████    ██    ██████  ██    ██",
      "██   ██      ██    ██    ██   ██ ██    ██",
      "██   ██ ███████    ██    ██   ██  ██████",
      " ",
      "    ███    ██ ██    ██ ██ ███    ███",
      "    ████   ██ ██    ██ ██ ████  ████",
      "    ██ ██  ██ ██    ██ ██ ██ ████ ██",
      "    ██  ██ ██  ██  ██  ██ ██  ██  ██",
      "    ██   ████   ████   ██ ██      ██",
    }
    dashboard.section.header.opts.hl = "DashboardHeader"
    dashboard.section.footer.opts.hl = "DashboardFooter"

    local function alpha_button(sc, txt)
      -- replace <leader> in shortcut text with LDR for nicer printing
      local sc_ = sc:gsub("%s", ""):gsub("LDR", "<Leader>")
      -- if the leader is set, replace the text with the actual leader key for nicer printing
      if vim.g.mapleader then sc = sc:gsub("LDR", vim.g.mapleader == " " and "SPC" or vim.g.mapleader) end
      -- return the button entity to display the correct text and send the correct keybinding on press
      return {
        type = "button",
        val = txt,
        on_press = function()
          local key = vim.api.nvim_replace_termcodes(sc_, true, false, true)
          vim.api.nvim_feedkeys(key, "normal", false)
        end,
        opts = {
          position = "center",
          text = txt,
          shortcut = sc,
          cursor = -2,
          width = 36,
          align_shortcut = "right",
          hl = "DashboardCenter",
          hl_shortcut = "DashboardShortcut",
        },
      }
    end
    local icons = require "user.config.icons"
    dashboard.section.buttons.val = {
      alpha_button("LDR n  ", icons.ui.FileNew .. "  New File  "),
      alpha_button("LDR f f", icons.ui.Search .. "  Find File  "),
      alpha_button("LDR f o", icons.ui.DefaultFile .. "  Recents  "),
      alpha_button("LDR f w", icons.ui.WordFile .. "  Find Word  "),
      alpha_button("LDR f '", icons.ui.Bookmarks .. "  Bookmarks  "),
      alpha_button("LDR S l", icons.ui.Refresh .. "  Last Session  "),
    }

    dashboard.config.layout = {
      { type = "padding", val = vim.fn.max { 2, vim.fn.floor(vim.fn.winheight(0) * 0.2) } },
      dashboard.section.header,
      { type = "padding", val = 5 },
      dashboard.section.buttons,
      { type = "padding", val = 3 },
      dashboard.section.footer,
    }
    dashboard.config.opts.noautocmd = true
    return dashboard
  end,

  config = function(_, opts)
    require("alpha").setup(opts.config)

    vim.api.nvim_create_autocmd("User", {
      pattern = "LazyVimStarted",
      desc = "Add Alpha dashboard footer",
      once = true,
      callback = function()
        local stats = require("lazy").stats()
        local ms = math.floor(stats.startuptime * 100 + 0.5) / 100
        opts.section.footer.val = { "Neovim loaded " .. stats.count .. " plugins   in " .. ms .. " ms" }
        pcall(vim.cmd.AlphaRedraw)
      end,
    })

    vim.api.nvim_create_autocmd({ "User", "BufWinEnter" }, {
      desc = "Disable status, tablines, and cmdheight for alpha",
      once = true,
      callback = function(args)
        if
          (
          (args.event == "User" and args.file == "AlphaReady")
          or (args.event == "BufWinEnter" and vim.api.nvim_get_option_value("filetype", { buf = args.buf }) == "alpha")
        ) and not vim.g.before_alpha
        then
          vim.g.before_alpha = {
            showtabline = vim.opt.showtabline:get(),
            laststatus = vim.opt.laststatus:get(),
            cmdheight = vim.opt.cmdheight:get(),
          }
          vim.opt.showtabline, vim.opt.laststatus, vim.opt.cmdheight = 0, 0, 0
        elseif
          vim.g.before_alpha
          and args.event == "BufWinEnter"
          and vim.api.nvim_get_option_value("buftype", { buf = args.buf }) ~= "nofile"
        then
          vim.opt.laststatus, vim.opt.showtabline, vim.opt.cmdheight =
          vim.g.before_alpha.laststatus, vim.g.before_alpha.showtabline, vim.g.before_alpha.cmdheight
          vim.g.before_alpha = nil
        end
      end,
    })

  end
}
