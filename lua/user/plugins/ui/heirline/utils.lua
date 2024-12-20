local M = {}

local extend_tbl = require("user.utils").extend_tbl
local env = require("user.plugins.ui.heirline.env")

--- Add left and/or right padding to a string
---@param str string the string to add padding to
---@param padding table a table of the format `{ left = 0, right = 0}` that defines the number of spaces to include to the left and the right of the string
---@return string # the padded string
function M.pad_string(str, padding)
  padding = padding or {}
  return str and str ~= "" and string.rep(" ", padding.left or 0) .. str .. string.rep(" ", padding.right or 0) or ""
end

--- A utility function to stylize a string with an icon from lspkind, separators, and left/right padding
---@param str? string the string to stylize
---@param opts? table options of `{ separator = { left = "|", right = "|" }, icon }`
---@return string # the stylized string
-- @usage local string = require("astronvim.utils.status").utils.stylize("Hello", { padding = { left = 1, right = 1 }, icon = { kind = "String" } })
function M.stylize(str, opts)
  opts = extend_tbl({
    separator = { left = "", right = "" },
    icon = "",
  }, opts)
  if not str or str == "" then return "" end
  local text = opts.icon ~= "" and opts.icon .. ' ' .. str or str
  return opts.separator.left .. text .. opts.separator.right
end

--- A condition function if the buffer filetype,buftype,bufname match a pattern.
---@param patterns table the table of patterns to match.
---@param bufnr number of the buffer to match (Default: 0 [current]).
---@return boolean # whether or not LSP is attached.
-- @usage local heirline_component = { provider = "Example Provider", condition = function() return require("heirline-components.core").condition.buffer_matches { buftype = { "terminal" } } end }
function M.buffer_matches(patterns, bufnr)
  for kind, pattern_list in pairs(patterns) do
    if env.buf_matchers[kind](pattern_list, bufnr) then return true end
  end
  return false
end


return M
