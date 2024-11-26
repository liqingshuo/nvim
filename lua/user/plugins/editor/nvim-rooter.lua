return {
  {
    "liqingshuo/nvim-rooter.lua",
    event = "BufReadPre",
    opts = {
      exclude_filetypes = {
        "neo-tree",
      }
    }
  },
}

