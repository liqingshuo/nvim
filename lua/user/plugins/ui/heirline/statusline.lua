local icons = require("user.config.icons")
local conditions = require("heirline.conditions")
local status_utils = require("user.plugins.ui.heirline.utils")

local fill = {
  provider = "%="
}

local space = {
  provider = " "
}

local vim_mode = {
  init = function(self)
    local modes = require("user.plugins.ui.heirline.env").modes
    local mode = vim.fn.mode(1)
    self.mode_text = modes[mode][1]
    self.mode_color = modes[mode][2]
  end,
  update = {
    "ModeChanged",
    pattern = "*:*",
    callback = vim.schedule_wrap(function()
      vim.cmd("redrawstatus")
    end),
  },
  provider = function(self)
    return status_utils.stylize("%2(" .. self.mode_text .. "%)", { separator = { left = " ", right = " " } })
  end,
  hl = function(self)
    return { bg = self.mode_color, fg = "bg" }
  end,
}

local work_dir = {
  init = function(self)
    self.icon = icons.ui.FolderClosed
    self.cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
  end,
  hl = { fg = "directory", },
  flexible = 10,
  {
    provider = function (self)
      return status_utils.stylize(self.cwd, { icon = self.icon, })
    end
  },
  {
    provider = function (self)
      return status_utils.stylize(vim.fn.fnamemodify(self.cwd, ":t"), { icon = self.icon, })
    end
  }
}

local git_branch = {
  init = function (self)
    self.branch = vim.b.gitsigns_head
  end,
  condition = conditions.is_git_repo,
  update = { "User", pattern = "GitSignsUpdate" },
  {
    provider = function (self)
      print("git_branch: ", self.branch)
      return status_utils.stylize(self.branch, { icon = icons.git.Branch, separator = { left = " ", right = " " } })
    end,
  } 
}

local file_info = {
  --space
  space,
  -- file type
  {
    provider = function (self)
      local devicons_avail, devicons = pcall(require, "nvim-web-devicons")
      if not devicons_avail then return "" end
      file_type = vim.bo.filetype
      ft_icon, _ = devicons.get_icon_by_filetype(file_type, { default = true })
      if not ft_icon then return "" end
      return status_utils.stylize(file_type, { icon = ft_icon })
    end
  },
  -- file encoding
  {
    provider = function (self)
      local enc = (vim.bo.fenc ~= '' and vim.bo.fenc) or vim.o.enc -- :h 'enc'
      enc =  enc ~= 'utf-8' and enc:upper() or enc
      return status_utils.stylize(enc, { separator = { left = " " } })
    end
  },
  --space
  space,
}

local git_diff = {
  init = function (self)
    self.status_dict = vim.b.gitsigns_status_dict
  end,
  condition = conditions.is_git_repo,
  update = { "User", pattern = "GitSignsUpdate" },
  -- added
  {
    provider = function (self)
      if self.status_dict.added == 0 then return "" end
      return status_utils.stylize(self.status_dict.added, { icon = icons.git.FileAdd, separator = { left = " "} })
    end
  },
  -- changed
  {
    provider = function (self)
      if self.status_dict.changed == 0 then return "" end
      return status_utils.stylize(self.status_dict.changed, { icon = icons.git.FileChange, separator = { left = " "} })
    end
  },
  -- removed
  {
    provider = function (self)
      if self.status_dict.removed == 0 then return "" end
      return status_utils.stylize(self.status_dict.removed, { icon = icons.git.FileDeleted, separator = { left = " "} })
    end
  },
  -- space
  space,
}

local cmd_info = {
  condition = function() return vim.opt.cmdheight:get() == 0 end,
  -- macro_recording
  {
    condition = function ()
      return vim.fn.reg_recording() ~= "" 
    end,
    update = {
      "RecordingEnter",
      "RecordingLeave",
    },
    provider = function (self)
      local register = vim.fn.reg_recording()
      register = "@" .. register
      return status_utils.stylize(register, { icon = icons.ui.MacroRecording, separator = { left = " " } })  
    end
  },
  -- search_count
  { 
    condition = function()
        return vim.v.hlsearch ~= 0
    end,
    provider = function (self)
      local search_ok, search = pcall(vim.fn.searchcount)
      if search_ok and type(search) == "table" and search.total then
        return status_utils.stylize(
          string.format(
            "%s%d/%s%d",
            search.current > search.maxcount and ">" or "",
            math.min(search.current, search.maxcount),
            search.incomplete == 2 and ">" or "",
            math.min(search.total, search.maxcount)
          ),
          { icon = icons.ui.Search, separator = { left = " " } }
        )
      end
    end
  },
  -- show_cmd
  {
    condition = function ()
      return vim.opt.showcmdloc:get() == "statusline"
    end,
    provider = function (self)
      return status_utils.stylize(("%%%d.%d(%%S%%)"):format(0, 5), { separator = { left = " " } })
    end
  }
}

local lsp = {
  update = {
    "LspAttach",
    "LspDetach",
    "BufEnter",
    callback = vim.schedule_wrap(function() vim.cmd.redrawstatus() end),
  },
  condition = conditions.lsp_attached,
  provider = function ()
    local names = {}
    for i, server in pairs(vim.lsp.get_active_clients({ bufnr = 0 })) do
      table.insert(names, server.name)
    end
    return status_utils.stylize(table.concat(names, " "),
                                { icon = icons.ui.ActiveLSP, separator = { left = " ", right = " " } } ) 
  end
}

local treesitter = {
  condition = function ()
    if not package.loaded["nvim-treesitter"] then return false end
    if type(bufnr) == "table" then bufnr = bufnr.bufnr end
    local parsers = require "nvim-treesitter.parsers"
    return parsers.has_parser(parsers.get_buf_lang(vim.api.nvim_get_current_buf()))
  end,
  update = { "OptionSet", pattern = "syntax" },
  provider = function (self)
    return status_utils.stylize("TS", { icon = icons.ui.ActiveTS, separator = { left = " ", right = " " } }) 
  end
}

local nav = {
  update = { "CursorMoved", "CursorMovedI", "BufEnter" },
  -- ruler
  {
    provider = function ()
      local padding_str = string.format("%%%dd:%%-%dd", 3, 2)
      local line = vim.fn.line "."
      local char = vim.fn.virtcol "."
      return status_utils.stylize(string.format(padding_str, line, char), { separator = { left = " "} })
    end
  },
  -- percentage
  {
    provider = function ()
      local text = "%2p%%"
      local current_line = vim.fn.line "."
      if current_line == 1 then
        text = "Top"
      elseif current_line == vim.fn.line "$" then
        text = "Bot"
      end
      return status_utils.stylize(text, { separator = { left = " "} })
    end
  },
  space
}

return {
  hl = { fg = "fg", bg = "bg" },
  vim_mode,
  space,
  work_dir,
  git_branch,
  file_info,
  git_diff,
  fill,
  cmd_info,
  fill,
  lsp,
  treesitter,
  nav
}
