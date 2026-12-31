local icu = (vim.env.HOMEBREW_PREFIX or "/home/linuxbrew/.linuxbrew") .. "/opt/icu4c/lib"
if vim.fn.has("linux") == 0 or vim.fn.isdirectory(icu) == 0 then
  return {}
end

-- Mason's Marksman needs ICU outside the system library search path.
local path = vim.env.LD_LIBRARY_PATH
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        marksman = {
          cmd_env = { LD_LIBRARY_PATH = path and path ~= "" and (icu .. ":" .. path) or icu },
        },
      },
    },
  },
}
