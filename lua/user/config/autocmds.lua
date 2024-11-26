local autocmd = vim.api.nvim_create_autocmd

local function augroup(name)
  return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

-- general_settings
local general_settings_group = augroup("general_settings")
-- windows close with q
autocmd("FileType", {
  group = general_settings_group,
  pattern = {
    "qf",
    "help",
    "man",
    "lspinfo"
  },
  callback = function (event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})
-- highlight when on_yank
autocmd("TextYankPost", {
  group = general_settings_group,
  pattern = "*",
  callback = function ()
    vim.highlight.on_yank({higroup = 'Visual', timeout = 200})
  end
})

--- wrap and check for spell in text filetypes
autocmd("FileType", {
  group = augroup("wrap_spell"),
  pattern = { "gitcommit", "markdown" },
  callback = function ()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- index
local index_group = augroup("index")
autocmd({ "BufRead", "BufNewFile" }, {
  group = index_group,
  pattern = { "*.h", "*.c", "*.cc", "*.cpp", "*.hpp", "*.hs" },
  callback = function (event)
    vim.bo[event.buf].tabstop = 2
    vim.bo[event.buf].shiftwidth = 2
    vim.bo[event.buf].softtabstop = 2
    vim.bo[event.buf].expandtab = true
  end
})

autocmd({ "BufRead", "BufNewFile" }, {
  group = index_group,
  pattern = { "*.python" },
  callback = function (event)
    vim.bo[event.buf].tabstop = 4
    vim.bo[event.buf].shiftwidth = 4
    vim.bo[event.buf].softtabstop = 4
    vim.bo[event.buf].expandtab = true
  end
})

autocmd({ "User", "BufWinEnter" }, {
  desc = "Disable status, tablines, and cmdheight for alpha",
  group = augroup("alpha_settings"),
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

autocmd("BufReadPre", {
  desc = "Disable certain functionality on very large files",
  group = augroup("large_buf", { clear = true }),
  callback = function(args)
    local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(args.buf))
    vim.b[args.buf].large_buf = (ok and stats and stats.size > vim.g.max_file.size)
      or vim.api.nvim_buf_line_count(args.buf) > vim.g.max_file.lines
  end,
})
