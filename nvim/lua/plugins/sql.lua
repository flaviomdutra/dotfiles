return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "sql" } },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { sql = { "pg_format" } },
      formatters = {
        pg_format = {
          cwd = function(_, ctx)
            return vim.fs.root(ctx.dirname, ".pg_format") or ctx.dirname
          end,
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = { sql = { "sqlfluff" } },
      linters = {
        sqlfluff = {
          args = {
            "lint",
            "--format=json",
            "--stdin-filename",
            function()
              return vim.api.nvim_buf_get_name(0)
            end,
            "-",
          },
        },
      },
    },
  },
}
