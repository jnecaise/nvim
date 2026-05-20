return {
  {
    "goolord/alpha-nvim",
    dependencies = {
      { "nvim-tree/nvim-web-devicons" },
    },

    config = function()
      local alpha = require("alpha")
      local dashboard = require("alpha.themes.startify")

      dashboard.section.header.val = {
        [[                                                                                                   ]],
        [[                         ▄                                ╓╦╦╦╦╦     ╒╦╦╦╕     ╓╦╦╦⌐    ,gæææ╦,    ]],
        [[                      ,▄█╢█▄                              ▓╣╣╣╣╣L    ▐╣╣╣▓     ▓╣╣╣[  ╒▓╣╣╣╣╣╣╣▓   ]],
        [[                    ,███▒╣▓██▄                            ╣╣╣╣╣╣▓    ▐╣╣╣╣L   ]╣╣╣╣[  ▓╣╣╣Γ ▐╣╣╣▓  ]],
        [[                  ▄████▌╣╣╣█████,                         ╣╣╣▓╣╣╣    ▐╣╣╣╣▓   ▓╣╣╣╣[  ╟╣╣╣L ╘▓╜"`  ]],
        [[                ▄██████╢╣╣╣▒██████▄                      ▐╣╣╣ ╣╣╣    ▐╣╣╣╣╣L ╔╣╣╣╣╣[  ▓╣╣╣▓        ]],
        [[              ▄███████▌╣╣╣╣╣████████▄                    ▓╣╣╣ ╣╣╣L   ▐╣╣╣╣╣▓ ▓╣╣╣╣╣[   ╚▓╣╣╣▓W     ]],
        [[           ,▄█████████╣╣╣╣╣╣╣█████████▄                  ▓╣╣▓ ╣╣╣▓   ▐╣╣╣╣▓╣▓╣▓╣╣╣╣[      ╨▓╣╣╣▓   ]],
        [[         ,███████████▒╣╣╣╣╣╣╣╫██████████▄                ╣╣╣▌ ▓╣╣╣   ▐╣╣╣╣▐╣╣╣╛╣╣╣╣[        ▐╣╣╣▓  ]],
        [[       ▄████████████▌╣╣╣╣╣╣╣╣╣█████████████,            ▐╣╣╣▓▓▓╣╣╣   ▐╣╣╣╣ ▓╣▓ ╣╣╣╣[  8▓╣╣L ▐╣╣╣▓  ]],
        [[     ▄█████████████▀▓╣╣╣╣╣╣╣╣╣╝██████████████▄          ▓╣╣╣╣╣╣╣╣╣L  ▐╣╣╣╣ ╘╣C ╣╣╣╣[  ╟╣╣╣Γ ▐╣╣╣▓  ]],
        [[   ▄█████████████▀    ▓╣╣╣╣▓╜    ▀█████████████▄        ╣╣╣╣  ]╣╣╣▓  ▐╣╣╣╣  ▓  ╣╣╣╣[  ╟╣╣╣▓@▓╣╣╣▀  ]],
        [[,▄█████████████▀        ▀▓▀        ▀█████████████▄_     ╣╣╣▓   ╣╣╣▓  ▐╣╣╣▓     ▓╣╣╣[   ▀▓╣╣╣╣╣▓▀   ]],
        [[                                                                                                   ]]
      }
      vim.api.nvim_set_hl(0, 'ams-red', { fg = '#FF3730', bg = '#FF3730' })
      vim.api.nvim_set_hl(0, 'ams-black', { fg = '#212322', bg = '#212322' })
      vim.api.nvim_set_hl(0, 'ams-white', { fg = '#FFFFFF', bg = '#FFFFFF' })

      vim.api.nvim_set_hl(0, 'ams-black-white', { fg = '#212322', bg = '#FFFFFF' })
      vim.api.nvim_set_hl(0, 'ams-red-white', { fg = '#FF3730', bg = '#FFFFFF' })

      local row0 = {
        { 'ams-white', 0, 300 }
      }
      local row1 = {
        { 'ams-black-white', 0,  60 }, { 'ams-red', 60, 76 }, { 'ams-white', 76, 83 },
        { 'ams-red',         83, 96 }, { 'ams-white', 96, 103 }, { 'ams-red', 103, 116 },
        { 'ams-white', 116, 122 }, { 'ams-red', 122, 134 }, { 'ams-white', 134, 150 }
      }
      local row2 = {
        { 'ams-white', 0,  22 }, { 'ams-black-white', 22, 26 }, { 'ams-black', 26, 27 },
        { 'ams-red',   27, 31 }, { 'ams-black', 31, 33 }, { 'ams-black-white', 33, 36 },
        { 'ams-white', 36, 68 }, { 'ams-red', 68, 87 }, { 'ams-white', 87, 91 },
        { 'ams-red',   91, 105 }, { 'ams-white', 105, 111 }, { 'ams-red', 111, 124 },
        { 'ams-white', 124, 126 }, { 'ams-red', 126, 156 }, { 'ams-white', 156, 170 }
      }
      local row3 = {
        { 'ams-black-white', 0,  30 }, { 'ams-red', 30, 37 }, { 'ams-black', 37, 43 },
        { 'ams-black-white', 43, 76 }, { 'ams-red', 76, 95 }, { 'ams-white', 95, 101 },
        { 'ams-red',   101, 117 }, { 'ams-white', 117, 120 }, { 'ams-red', 120, 134 },
        { 'ams-white', 134, 136 }, { 'ams-red', 136, 150 }, { 'ams-white', 150, 151 },
        { 'ams-red', 151, 164 }, { 'ams-white', 164, 170 }
      }
      local row4 = {
        { 'ams-black-white', 0,  33 }, { 'ams-red', 33, 46 }, { 'ams-black-white', 46, 86 },
        { 'ams-red',         86, 106 }, { 'ams-white', 106, 111 }, { 'ams-red', 111, 129 },
        { 'ams-white', 129, 132 }, { 'ams-red', 132, 148 }, { 'ams-white', 148, 150 },
        { 'ams-red',   150, 163 }, { 'ams-white', 163, 164 }, { 'ams-red', 164, 175 },
        { 'ams-white', 175, 180 }
      }
      local row5 = {
        { 'ams-black-white', 0,  35 }, { 'ams-red', 35, 50 }, { 'ams-black-white', 50, 95 },
        { 'ams-red',         95, 105 }, { 'ams-white', 105, 108 }, { 'ams-red', 108, 118 },
        { 'ams-white', 118, 121 }, { 'ams-red', 121, 140 }, { 'ams-white', 140, 141 },
        { 'ams-red',   141, 160 }, { 'ams-white', 160, 162 }, { 'ams-red', 162, 176 },
        { 'ams-white', 176, 190 }
      }
      local row6 = {
        { 'ams-black-white', 0,   38 }, { 'ams-red', 38, 54 }, { 'ams-black-white', 54, 103 },
        { 'ams-red',         103, 114 }, { 'ams-white', 114, 116 }, { 'ams-red', 116, 126 },
        { 'ams-white', 126, 129 }, { 'ams-red', 129, 148 }, { 'ams-white', 148, 151 },
        { 'ams-red',   151, 170 }, { 'ams-white', 170, 173 }, { 'ams-red', 173, 193 },
        { 'ams-white', 193, 200 }
      }
      local row7 = {
        { 'ams-black-white', 0,   40 }, { 'ams-red', 40, 62 }, { 'ams-black-white', 62, 111 },
        { 'ams-red',         111, 121 }, { 'ams-white', 121, 124 }, { 'ams-red', 124, 134 },
        { 'ams-white', 134, 139 }, { 'ams-red', 139, 182 }, { 'ams-white', 182, 190 },
        { 'ams-red',   190, 206 }, { 'ams-white', 206, 220 }
      }
      local row8 = {
        { 'ams-black-white', 0,   43 }, { 'ams-red', 43, 69 }, { 'ams-black-white', 69, 119 },
        { 'ams-red',         119, 129 }, { 'ams-white', 129, 132 }, { 'ams-red', 132, 142 },
        { 'ams-white', 142, 147 }, { 'ams-red', 147, 190 }, { 'ams-white', 190, 198 },
        { 'ams-red',   198, 212 }, { 'ams-white', 212, 220 }
      }
      local row9 = {
        { 'ams-black-white', 0,  46 }, { 'ams-black', 46, 48 }, { 'ams-red', 47, 76 },
        { 'ams-black-white', 76, 128 }, { 'ams-white', 128, 130 }, { 'ams-red', 128, 157 },
        { 'ams-white', 157, 161 }, { 'ams-red', 161, 175 }, { 'ams-white', 175, 177 },
        { 'ams-red',   177, 184 }, { 'ams-white', 184, 187 }, { 'ams-red', 187, 200 },
        { 'ams-white', 200, 202 }, { 'ams-red', 202, 213 }, { 'ams-white', 213, 214 },
        { 'ams-red',   214, 228 }, { 'ams-white', 228, 240 }
      }
      local row10 = {
        { 'ams-black-white', 0,   48 }, { 'ams-red', 48, 81 }, { 'ams-black-white', 81, 138 },
        { 'ams-red',         138, 169 }, { 'ams-black-white', 169, 171 }, { 'ams-red', 171, 185 },
        { 'ams-black-white', 185, 187 }, { 'ams-red', 187, 194 }, { 'ams-black-white', 194, 195 },
        { 'ams-red',         195, 208 }, { 'ams-black-white', 208, 210 }, { 'ams-red', 210, 223 },
        { 'ams-black-white', 223, 225 }, { 'ams-red', 225, 238 }, { 'ams-black-white', 238, 250 }
      }
      local row11 = {
        { 'ams-black-white', 0,   52 }, { 'ams-red', 52, 72 }, { 'ams-black-white', 72, 130 },
        { 'ams-red',         130, 140 }, { 'ams-black-white', 140, 144 }, { 'ams-red', 144, 156 },
        { 'ams-black-white', 156, 159 }, { 'ams-red', 159, 172 }, { 'ams-black-white', 172, 176 },
        { 'ams-red',         176, 179 }, { 'ams-black-white', 179, 181 }, { 'ams-red', 181, 194 },
        { 'ams-black-white', 194, 196 }, { 'ams-red', 196, 222 }, { 'ams-red-white', 222, 240 }
      }
      local row12 = {
        { 'ams-black-white', 0,  54 }, { 'ams-red-white', 54, 57 }, { 'ams-red', 57, 60 },
        { 'ams-red-white',   60, 63 }, { 'ams-black-white', 63, 122 }, { 'ams-red', 122, 132 },
        { 'ams-black-white', 132, 137 }, { 'ams-red', 137, 147 }, { 'ams-black-white', 147, 151 },
        { 'ams-red',         151, 164 }, { 'ams-black-white', 164, 171 }, { 'ams-red', 171, 184 },
        { 'ams-red-white', 184, 190 }, { 'ams-red', 190, 209 }, { 'ams-red-white', 209, 220 }
      }
      local row13 = {
        { 'ams-white', 0, 200 }
      }
      dashboard.section.header.opts = {
        hl = {
          row0, row1, row2, row3, row4, row5,
          row6, row7, row8, row9, row10, row11,
          row12, row13
        }
      }

      alpha.setup(dashboard.opts)

      alpha.setup(dashboard.opts)
    end,
  },
}
