return {
  {
    dir = "~/git/taichi",
    lazy = false,
    config = true,
    priority = 1000,
    config = function ()
      require("taichi").setup()
      vim.cmd([[colorscheme taichi]])
    end
  },
}
