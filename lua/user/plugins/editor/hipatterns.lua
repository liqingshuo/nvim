return {
  {
    "echasnovski/mini.hipatterns",
    event = "BufReadPre",
    opts = {
      highlighters = {
        hsluv_color = {
          pattern = "hsluv%(%d+,? %d+,? %d+%)",
          group = function(_, match)
            local hsluv = require("user.utils.hsluv")
            local h, s, l = match:match("hsluv%((%d+),? (%d+),? (%d+)%)")
            h, s, l = tonumber(h), tonumber(s), tonumber(l)
            local hex_color = hsluv.hsluv_to_hex({h, s, l})
            return MiniHipatterns.compute_hex_color_group(hex_color, "bg")
          end,
        },
      },
    }
  },
}
