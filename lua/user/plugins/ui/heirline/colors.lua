return function()
  utils = require("heirline.utils")
  local default_colors = {
    none = "NONE",
    fg = "#abb2bf",
    bg = "#1e222a",
    dark_bg = "#2c323c",
    blue = "#61afef",
    green = "#98c379",
    grey = "#5c6370",
    bright_grey = "#777d86",
    dark_grey = "#5c5c5c",
    orange = "#ff9640",
    purple = "#c678dd",
    bright_purple = "#a9a1e1",
    red = "#e06c75",
    bright_red = "#ec5f67",
    white = "#c9c9c9",
    yellow = "#e5c07b",
    bright_yellow = "#ebae34",
  }
  local colors = require("onelight").get_colors()
  return {
    normal = colors.ui.cyan,
    insert = colors.ui.green,
    command = colors.ui.orange,
    visual = colors.ui.purple,
    directory = colors.ui.blue,
    branch = colors.ui.orange,
    diff_added = colors.syntax.green,
    diff_removed = colors.syntax.red,
    diff_changed = colors.syntax.blue,
    lsp = colors.ui.green,
    ts = colors.ui.blue,
    fg = colors.ui.text,
    bg = colors.ui.statusline,
  }  
end
