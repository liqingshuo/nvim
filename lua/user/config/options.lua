-- UI
vim.opt.number = true                                            -- set numbered lines
vim.opt.relativenumber = false                                   -- set relative numbered lines
vim.opt.cursorline = false                                       -- highlight the current line
vim.opt.wrap = false                                             -- display lines as one long line
vim.opt.backup = false                                           -- creates a backup file
vim.opt.swapfile = false                                         -- creates a swapfile
vim.opt.undofile = true                                          -- enable persistent undo
vim.opt.writebackup = false                                      -- if a file is being edited by another program (or was written to file while editing with another program), it is not allowed to be edited
vim.opt.incsearch = true                                         -- while typing a search command, show where the pattern, as it was typed so far, matches
vim.opt.hlsearch = true                                          -- highlight all matches on previous search pattern
vim.opt.showmode = false                                         -- we don't need to see things like -- INSERT -- anymore
vim.opt.ignorecase = true                                        -- ignore case in search patterns
vim.opt.smartcase = true                                         -- smart case, override the 'ignorecase' option if the pattern contains unpper case
vim.opt.autoindent = true                                        -- copy indent from current line when starting a new line
vim.opt.smartindent = true                                       -- make indenting smarter again
vim.opt.splitbelow = true                                        -- force all horizontal splits to go below current window
vim.opt.splitright = true                                        -- force all vertical splits to go to the right of current window
vim.opt.termguicolors = true                                     -- set term gui colors (most terminals support this)
vim.opt.expandtab = true                                         -- convert tabs to spaces
vim.opt.showcmd = true                                           -- show (partial) command in the last line of the screen
vim.opt.wildmenu = true                                          -- when 'wildmenu' is on, command-line completion operates in an enhanced mode
vim.opt.ruler = true                                             -- show the line and column number of the cursor position, separated by a comma
vim.opt.foldenable = false                                       -- when off, all folds are open
vim.opt.fixendofline = false                                     -- don't add newline at the end of file
vim.opt.background = 'light'                                     -- background color
vim.opt.clipboard = "unnamedplus"                                -- allows neovim to access the system clipboard
vim.opt.cmdheight = 0                                            -- more space in the neovim command line for displaying messages
vim.opt.completeopt = { "menuone", "noselect" }                  -- mostly just for cmp
vim.opt.conceallevel = 0                                         -- so that `` is visible in markdown files
vim.opt.fileencoding = "utf-8"                                   -- the encoding written to a file
vim.opt.encoding = "utf-8"                                       -- the encoding used inside vim, it applies to text in the buffers, registers...
vim.opt.fileencodings =
"utf-8,ucs-bom,gb18030,gbk,gb2312,cp936"                         -- this is a list of character encodings considered when starting to edit an existing file.
vim.opt.pumheight = 10                                           -- pop up menu height
vim.opt.showtabline = 2                                          -- always show tabs
vim.opt.timeoutlen = 300                                         -- time to wait for a mapped sequence to complete (in milliseconds), use for which-key
vim.opt.updatetime = 200                                         -- faster completion (4000ms default)
vim.opt.shiftwidth = 2                                           -- the number of spaces inserted for each indentation
vim.opt.tabstop = 2                                              -- insert 2 spaces for a tab
vim.opt.numberwidth = 1                                          -- set number column width to 2 {default 4}
vim.opt.signcolumn = "yes"                                       -- always show the sign column, otherwise it would shift the text each time
vim.opt.scrolloff = 8                                            -- minimal number of screen lines to keep above and below the cursor
vim.opt.sidescrolloff = 8                                        -- the minimal number of screen columns to keep to the left and to the right of the cursor if 'nowrap' is set
vim.opt.guifont = "Hack:h14"                                     -- the font used in graphical neovim applications
vim.opt.foldmethod = "syntax"                                    -- the kind of folding used for the current window
vim.opt.wildmode = { "longest:full", "full" }                    -- bash-like tab completion on command line
vim.opt.shell = "/bin/bash"                                      -- name of the shell to use for ! and :! commands
vim.opt.shortmess:append "c"
vim.opt.whichwrap:append "<,>,[,],h,l"
vim.opt.jumpoptions:append "stack"
vim.opt.formatoptions:remove { "c", "r", "0" }
vim.opt.laststatus = 3                                          -- global statusline
vim.opt.showcmdloc = 'statusline'                               -- show cmd on statusline


-- leader key
vim.keymap.set("n", ",", ";", { silent = true })
vim.keymap.set({ "n", "v" }, ";", "<Nop>", { silent = true })

vim.g.mapleader = ";"
vim.g.maplocalleader = " "
vim.g.max_file = { size = 100 * 1024, lines = 10000 }

-- tab
vim.t.bufs = vim.t.bufs or vim.api.nvim_list_bufs()
