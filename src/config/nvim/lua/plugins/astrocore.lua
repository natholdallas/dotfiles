-- AstroCore provides a central place to modify mappings, vim options, autocommands, and more!
-- Configuration documentation can be found with `:h astrocore`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    filetypes = {
      extension = {
        ["code-workspace"] = "jsonc",
        ["json"] = "jsonc",
        ["rasi"] = "rasi",
        ["dae"] = "conf",
        ["env"] = "conf",
      },
      filename = {
        ["deploy.conf"] = "sh",
      },
    },
    sessions = {
      autosave = { cwd = true, last = false },
    },
    -- Configure core features of AstroNvim
    features = {
      large_buf = { size = 1024 * 500, lines = 10000 }, -- set global limits for large files for disabling features like treesitter
      autopairs = true, -- enable autopairs at start
      cmp = true, -- enable completion at start
      diagnostics = { virtual_text = true, virtual_lines = false }, -- diagnostic settings on startup
      highlighturl = true, -- highlight URLs at start
      notifications = true, -- enable notifications at start
    },
    -- Diagnostics configuration (for vim.diagnostics.config({...})) when diagnostics are on
    diagnostics = {
      virtual_text = true,
      underline = true,
    },
    -- vim options can be configured here
    options = {
      opt = { -- vim.opt.<key>
        relativenumber = true, -- sets vim.opt.relativenumber
        number = true, -- sets vim.opt.number
        spell = false, -- sets vim.opt.spell
        signcolumn = "no", -- sets vim.opt.signcolumn to auto
        wrap = false, -- sets vim.opt.wrap
      },
      g = {},
    },
    mappings = {
      n = {
        ["L"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["H"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        ["O"] = {
          function()
            vim.lsp.buf.code_action {
              ---@diagnostic disable-next-line: missing-fields
              context = { only = { "source.organizeImports" } },
              apply = true,
            }
          end,
          desc = "Organize Imports",
        },
      },
      x = {
        ["p"] = { [["_dP]], desc = "Paste without overwriting reg" }, -- select a word and paste without overwriting the clipboard
      },
    },
  },
}
