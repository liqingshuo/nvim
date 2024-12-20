local utils = require("heirline.utils")
local conditions = require("heirline.conditions")
local icons = require("user.config.icons")
local status_utils = require("user.plugins.ui.heirline.utils")

local space = {
    provider = " "
}

local fill = {
  provider = "%="
}

---Get the names of all current listed buffers
---@return table
local function get_current_filenames()
    local listed_buffers = vim.tbl_filter(
        function(bufnr) return vim.bo[bufnr].buflisted and vim.api.nvim_buf_is_loaded(bufnr) end,
        vim.api.nvim_list_bufs()
    )

    return vim.tbl_map(vim.api.nvim_buf_get_name, listed_buffers)
end

---Get unique name for the current buffer
---@param filename string
---@param shorten boolean
---@return string
local function get_unique_filename(filename, shorten)
    local filenames = vim.tbl_filter(
        function(filename_other) return filename_other ~= filename end,
        get_current_filenames()
    )

    if shorten then
        filename = vim.fn.pathshorten(filename)
        filenames = vim.tbl_map(vim.fn.pathshorten, filenames)
    end

    -- Reverse filenames in order to compare their names
    filename = string.reverse(filename)
    filenames = vim.tbl_map(string.reverse, filenames)

    local index

    -- For every other filename, compare it with the name of the current file char-by-char to
    -- find the minimum index `i` where the i-th character is different for the two filenames
    -- After doing it for every filename, get the maximum value of `i`
    if next(filenames) then
        index = math.max(unpack(vim.tbl_map(function(filename_other)
            for i = 1, #filename do
                -- Compare i-th character of both names until they aren't equal
                if filename:sub(i, i) ~= filename_other:sub(i, i) then return i end
            end
            return 1
        end, filenames)))
    else
        index = 1
    end

    -- Iterate backwards (since filename is reversed) until a "/" is found
    -- in order to show a valid file path
    while index <= #filename do
        if filename:sub(index, index) == "/" then
            index = index - 1
            break
        end

        index = index + 1
    end

    local unique_filename = string.reverse(string.sub(filename, 1, index))
    local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":t") .. "/"
    local function startswith(str, prefix)
        return string.sub(str, 1, string.len(prefix)) == prefix
    end
    if startswith(unique_filename, cwd) then
        unique_filename = string.sub(unique_filename, string.len(cwd) + 1, string.len(unique_filename))
    end
    return unique_filename
end

local tabline_unique_filename = {
    provider = function(self)
        return get_unique_filename(self.filename)
    end,
    hl = function(self)
        return { bold = self.is_active or self.is_visible, italic = true }
    end,
}

local tabline_file_flags = {
    {
        condition = function(self)
            return vim.api.nvim_buf_get_option(self.bufnr, "modified")
        end,
        provider = " ● ", --"[+]",
        hl = { fg = "green" },
    },
    {
        condition = function(self)
            return not vim.api.nvim_buf_get_option(self.bufnr, "modifiable")
                or vim.api.nvim_buf_get_option(self.bufnr, "readonly")
        end,
        provider = function(self)
            if vim.api.nvim_buf_get_option(self.bufnr, "buftype") == "terminal" then
                return "  "
            else
                return ""
            end
        end,
        hl = { fg = "orange" },
    },
    {
        condition = function(self)
            return not vim.api.nvim_buf_is_loaded(self.bufnr)
        end,
        -- a downright arrow
        provider = " 󰘓 ", --󰕁 
        hl = { fg = "gray" },
    },
}

local file_icon = {
    init = function(self)
        local filename = self.filename
        local extension = vim.fn.fnamemodify(filename, ":e")
        self.icon, self.icon_color =
            require("nvim-web-devicons").get_icon_color(filename, extension, { default = true })
    end,
    provider = function(self)
        return self.icon and (self.icon .. " ")
    end,
    hl = function(self)
        return { fg = self.icon_color }
    end,
}

local tabline_filename_block = {
    init = function(self)
        self.filename = vim.api.nvim_buf_get_name(self.bufnr)
    end,
    hl = function(self)
        if self.is_active then
            return "TabLineSel"
        elseif not vim.api.nvim_buf_is_loaded(self.bufnr) then
            return { fg = "gray" }
        else
            return "TabLine"
        end
    end,
    on_click = {
        callback = function(self, minwid, nclicks)
            if nclicks == 1 then
                vim.api.nvim_win_set_buf(0, minwid)
            elseif nclicks == 2 then
                if vim.t.winrestcmd then
                    vim.cmd(vim.t.winrestcmd)
                    vim.t.winrestcmd = nil
                else
                    vim.t.winrestcmd = vim.fn.winrestcmd()
                    vim.cmd.wincmd("|")
                    vim.cmd.wincmd("_")
                end
            end
        end,
        minwid = function(self)
            return self.bufnr
        end,
        name = "heirline_tabline_buffer_callback",
    },
    file_icon,
    tabline_unique_filename,
    tabline_file_flags,
}

local tabline_close_button = {
    condition = function(self)
        -- return not vim.bo[self.bufnr].modified
        return not vim.api.nvim_buf_get_option(self.bufnr, "modified")
    end,
    { provider = " " },
    {
        provider = icons.ui.Close,
        hl = { fg = "gray" },
        on_click = {
            callback = function(_, minwid)
                vim.schedule(function()
                    vim.api.nvim_buf_delete(minwid, { force = false })
                    vim.cmd.redrawtabline()
                end)
            end,
            minwid = function(self)
                return self.bufnr
            end,
            name = "heirline_tabline_close_buffer_callback",
        },
    },
}

local tabline_picker = {
    condition = function(self)
        return self._show_picker
    end,
    init = function(self)
        local bufname = vim.api.nvim_buf_get_name(self.bufnr)
        bufname = vim.fn.fnamemodify(bufname, ":t")
        local label = bufname:sub(1, 1)
        local i = 2
        while self._picker_labels[label] do
            label = bufname:sub(i, i)
            if i > #bufname then
                break
            end
            i = i + 1
        end
        self._picker_labels[label] = self.bufnr
        self.label = label
    end,
    provider = function(self)
        return self.label
    end,
    hl = { fg = "red", bold = true },
}

vim.keymap.set("n", "gbp", function()
    local tabline = require("heirline").tabline
    local buflist = tabline._buflist[1]
    buflist._picker_labels = {}
    buflist._show_picker = true
    vim.cmd.redrawtabline()
    local char = vim.fn.getcharstr()
    local bufnr = buflist._picker_labels[char]
    if bufnr then
        vim.api.nvim_win_set_buf(0, bufnr)
    end
    buflist._show_picker = false
    vim.cmd.redrawtabline()
end)

local tabline_buffer_block = {
    hl = function(self)
        if not self.is_active then
            return "TabLine"
        else
            return "TabLineSel"
        end
    end,
    -- condition = function (self)
    --   return self.is_visible
    -- end,
    space,
    tabline_picker,
    tabline_filename_block,
    tabline_close_button,
    space,
}

local get_bufs = function()
    return vim.tbl_filter(function(bufnr)
        return vim.api.nvim_buf_get_option(bufnr, "buflisted")
    end, vim.api.nvim_list_bufs())
end

local buflist_cache = {}

vim.api.nvim_create_autocmd({ "VimEnter", "UIEnter", "BufAdd", "BufDelete" }, {
    callback = function(args)
        vim.schedule(function()
            local buffers = get_bufs()
            for i, v in ipairs(buffers) do
                buflist_cache[i] = v
            end
            for i = #buffers + 1, #buflist_cache do
                buflist_cache[i] = nil
            end

            -- if #buflist_cache > 1 then
            --     vim.o.showtabline = 2
            -- elseif vim.o.showtabline ~= 1 then --otheriwise it breaks startup screen
            --     vim.o.showtabline = 1
            -- end
        end)
    end,
})

local bufferline = utils.make_buflist(
    tabline_buffer_block,
    { provider = icons.ui.ArrowCircleLeft, hl = { fg = "gray" } },
    { provider = icons.ui.ArrowCircleRight, hl = { fg = "gray" } },
    function() return vim.t.bufs or {} end,
    false
)

local tab_page = {
  {
    provider = function(self)
      return (self and self.tabnr) and "%" .. self.tabnr .. "T " .. self.tabnr .. " %T" or ""
      -- return " %" .. self.tabnr .. "T" .. self.tabnr .. " "
    end,
    hl = function(self)
      if not self.is_active then
        return "TabLine"
      else
        return "TabLineSel"
      end
    end,
  },
  update = { "TabNew", "TabClosed", "TabEnter", "TabLeave", "WinNew", "WinClosed" },
}

local tab_page_close = {
    provider = " " .. icons.ui.Close .. " ",
    hl = "TabLine",
    on_click = {
      callback = function() require("user.utils.buffer").close_tab() end,
      name = "heirline_tabline_close_tab_callback",
    },
}

local tab_pages = {
    condition = function()
        return #vim.api.nvim_list_tabpages() >= 2
    end,
    utils.make_tablist(tab_page),
    tab_page_close,
}

local tabline_conditional_padding = {
    static = {
        pattern = {
            filetype = { "aerial", "dapui_.", "dap%-repl", "neo%-tree", "NvimTree", "edgy", "calltree" },
            buftype = { "nofile" }
        }
    },
    condition = function(self)
        self.winid = vim.api.nvim_tabpage_list_wins(0)[1]
        return status_utils.buffer_matches(
            self.pattern,
            vim.api.nvim_win_get_buf(self.winid)
        )
    end,
    -- Amount of padding is self-caltulated based on the opened panel.
    provider = function(self)
        return string.rep(" ", vim.api.nvim_win_get_width(self.winid) + 1)
    end,
}

local tabline = {
  tabline_conditional_padding,
  bufferline,
  fill,
  tab_pages,
}

return tabline
