---@type LazySpec
return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        sh = { "shfmt" },
        bash = { "shfmt" },
        markdown = { "prettierd" },
        ["markdown.mdx"] = { "prettierd" },
      },
      formatters = {
        shfmt = { prepend_args = { "-i", "2" } },
      },
      format_on_save = false,
    },
  },
}
