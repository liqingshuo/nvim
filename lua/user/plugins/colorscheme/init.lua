return {
  {
    dir = "~/git/onelight",
    lazy = false,
    config = true,
    priority = 1000,
    config = function ()
      require("onelight").setup()
      vim.cmd([[colorscheme onelight]])
    end
  },
}
