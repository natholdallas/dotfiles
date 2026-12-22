-- You can also add or configure plugins by creating files in this `plugins/` folder
-- Here are some examples:

---@type LazySpec
return {
  -- use mason-lspconfig to configure LSP installations
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = {
      ensure_installed = { "prettierd" },
    },
  },

  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    dependencies = {
      {
        "AstroNvim/astrocore",
        opts = {
          mappings = {
            x = {
              ["S"] = {
                function() vim.api.nvim_feedkeys("ysiw", "v", true) end,
                desc = "Add surrounding",
              },
            },
          },
        },
      },
    },
    config = function() require("nvim-surround").setup {} end,
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      filesystem = {
        filtered_items = {
          hide_dotfiles = true, -- . 开头文件
          hide_gitignored = true, -- gitignore
          hide_hidden = false, -- 系统隐藏文件
          hide_by_name = { ".git" }, -- 文件名隐藏
        },
      },
    },
  },

  {
    "Saghen/blink.cmp",
    optional = true,
    opts = function(_, opts)
      opts.keymap["<Tab>"] = { "select_next", "fallback" }
      opts.keymap["<S-Tab>"] = { "select_prev", "fallback" }
    end,
  },

  {
    "nvim-pack/nvim-spectre",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    keys = {
      { "<leader>ts", '<cmd>lua require("spectre").toggle()<CR>', desc = "Toggle Spectre (Global Search/Replace)" },
    },
  },
}
