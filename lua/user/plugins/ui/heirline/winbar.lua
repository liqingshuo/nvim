local icons = require("user.config.icons")
local conditions = require("heirline.conditions")
local status_utils = require("user.plugins.ui.heirline.utils")

local fill = {
  provider = "%="
}

local filename = {
  update = "BufEnter",
  provider = function ()
    local devicons_avail, devicons = pcall(require, "nvim-web-devicons")
    if not devicons_avail then return "" end
    file_type = vim.bo.filetype
    ft_icon, _ = devicons.get_icon_by_filetype(file_type, { default = true })
    if not ft_icon then return "" end
    local filename = vim.api.nvim_buf_get_name(0)
    local filename = vim.fn.fnamemodify(filename, ":.")
    if filename == "" then filename = "[No Name]" end
    return status_utils.stylize(filename, { icon = ft_icon, separator = { left = " ", right = " " } })
  end
  
}

local diagnostics = {
  init = function (self)
    self.errors = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
    self.warnings = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.WARN })
    self.hints = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.HINT })
    self.info = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.INFO })    
  end,
  condition = conditions.has_diagnostics,
  update = { "DiagnosticChanged", "BufEnter" },
  -- errors
  {
    provider = function (self)
      return self.errors > 0 and status_utils.stylize(tostring(self.errors), { icon = icons.diagnostics.BoldError, separator = { left = " "} } )
    end
  },
  -- warnings
  {
    provider = function (self)
      return self.warnings > 0 and status_utils.stylize(tostring(self.warnings), { icon = icons.diagnostics.BoldWarning, separator = { left = " "} } )
    end
  },
  -- hints
  {
    provider = function (self)
      return self.hints > 0 and status_utils.stylize(tostring(self.hints), { icon = icons.diagnostics.BoldHint, separator = { left = " "} } )
    end
  },
  -- info
  {
    provider = function (self)
      return self.info > 0 and status_utils.stylize(tostring(self.info), { icon = icons.diagnostics.BoldInformation, separator = { left = " "} } )
    end
  },
  space,
}

local breadcrumbs = {
  flexible = 3,
  hl = 'Normal',
  update = 'CursorMoved',
  condition = function()
    return package.loaded["aerial"]
  end,
  static = {
    encode_pos = function(line, col, winnr)
      return bit.bor(bit.lshift(line, 16), bit.lshift(col, 6), winnr)
    end,
    decode_pos = function(c)
      return bit.rshift(c, 16), bit.band(bit.rshift(c, 6), 1023), bit.band(c, 63)
    end,
  },
  {
    provider = function(self)
      local data = require('aerial').get_location(true) or {}
      local children = {}

      -- create a child for each level
      for i, d in ipairs(data) do
        local hlgroup = string.format('Aerial%sIcon', d.kind)
        local child = {
          {
            provider = string.format('%s', d.icon),
            hl = vim.fn.hlexists(hlgroup) == 1 and hlgroup or nil,
          },
          { provider = string.gsub(d.name, '%%', '%%%%'):gsub('%s*->%s*', '') },
          on_click = {
            minwid = self.encode_pos(d.lnum, d.col, self.winnr),
            callback = function(_, minwid)
              local lnum, col, winnr = self.decode_pos(minwid)
              vim.api.nvim_win_set_cursor(vim.fn.win_getid(winnr), { lnum, col })
            end,
            name = 'breadcrumbs',
          },
        }

        if #data >= 1 and i < #data then
          table.insert(child, { provider = ' > ', hl = { fg = 'cyan' } })
        end

        table.insert(children, child)
      end

      -- instantiate the new child, overwriting the previous one
      self[1] = self:new(children, 1)
    end,
  },
  { provider = '' },
}

return {
  fallthrough = false,
  -- inactive
  {
    condition = function()
      return not conditions.is_active()
    end,
    filename,
  },
  -- active
  {
    condition = function()
      return conditions.is_active()
    end,
    breadcrumbs,
    fill,
    diagnostics,
  }
}
