local prettier_plugin_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "prettier-plugins")
local slidev_plugin = vim.fs.joinpath(prettier_plugin_dir, "node_modules/prettier-plugin-slidev-vue/index.js")
local slidev_prettier = vim.fs.joinpath(prettier_plugin_dir, "node_modules/.bin/prettier")

local function is_slidev_markdown(bufnr)
  local root = vim.fs.root(bufnr, { "slides.md" })
  if not root then
    return false
  end

  local name = vim.fs.normalize(vim.api.nvim_buf_get_name(bufnr))
  local rel = name:sub(#vim.fs.normalize(root) + 2)
  return rel == "slides.md" or rel:match("^pages/.*%.md$") ~= nil
end

return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      fish = { "fish_indent" },
      sh = { "shfmt" },
      markdown = function(bufnr)
        if is_slidev_markdown(bufnr) then
          if vim.uv.fs_stat(slidev_plugin) and vim.uv.fs_stat(slidev_prettier) then
            return { "slidev_prettier" }
          end
          -- Fallback when setup-nvim-prettier-plugins.sh has not been run yet.
          return { "slidev" }
        end
        return { "prettier" }
      end,
    },
    formatters = {
      slidev_prettier = {
        command = slidev_prettier,
        args = {
          "--parser",
          "slidev",
          "--plugin",
          slidev_plugin,
          "--stdin-filepath",
          "$FILENAME",
        },
        stdin = true,
        cwd = require("conform.util").root_file({ "slides.md" }),
      },
      slidev = {
        command = "pnpm",
        args = { "exec", "slidev", "format", "$FILENAME" },
        stdin = false,
        cwd = require("conform.util").root_file({ "slides.md" }),
      },
    },
  },
}
