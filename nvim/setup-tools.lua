-- Run independently of LazyVim so automatic installation cannot race Mason.
local action = assert(arg[1])
local data = vim.fn.stdpath("data")
local base = data .. "/mason"
local tools = {
  "jdtls",
  "java-debug-adapter",
  "java-test",
  "gopls",
  "gofumpt",
  "goimports",
  "pyright",
  "ruff",
  "lua-language-server",
  "marksman",
  "stylua",
  "shfmt",
  "pgformatter",
  "sqlfluff",
  "vtsls",
  "eslint-lsp",
  "prettier",
  "json-lsp",
  "yaml-language-server",
  "tailwindcss-language-server",
  "dockerfile-language-server",
  "docker-compose-language-service",
  "hadolint",
  "terraform",
  "terraform-ls",
  "tflint",
}

local function check()
  local missing = {}
  for _, name in ipairs(tools) do
    if vim.fn.filereadable(base .. "/packages/" .. name .. "/mason-receipt.json") == 0 then
      table.insert(missing, name)
    end
  end
  for _, cmd in ipairs({
    "jdtls",
    "gopls",
    "pyright-langserver",
    "ruff",
    "lua-language-server",
    "marksman",
    "vtsls",
    "vscode-eslint-language-server",
    "prettier",
    "pg_format",
    "sqlfluff",
    "vscode-json-language-server",
    "yaml-language-server",
    "tailwindcss-language-server",
    "docker-langserver",
    "docker-compose-langserver",
    "terraform",
    "terraform-ls",
    "tflint",
    "hadolint",
  }) do
    if vim.fn.executable(base .. "/bin/" .. cmd) == 0 then
      table.insert(missing, "bin/" .. cmd)
    end
  end
  assert(#missing == 0, "Missing Mason tools: " .. table.concat(missing, ", ") .. ". Run bash ~/.config/setup.sh tools")
  print("Mason packages and language server executables OK")
end

if action == "check" then
  return check()
end

vim.opt.runtimepath:prepend(data .. "/lazy/mason.nvim")
require("mason").setup()
local registry = require("mason-registry")
registry.refresh()

-- Eclipse rotates snapshots. Only override an expired snapshot in this process.
local function resolve_java(pkg)
  local source = pkg.spec.source
  local version = source.id:match("@v([%d.]+)$")
  local downloads = source.download
  local template = downloads and downloads[1] and downloads[1].files["jdtls.tar.gz"]
  local prefix = "https://download.eclipse.org/jdtls/snapshots/"
  if not version or not template or not vim.startswith(template, prefix) then
    return
  end
  local url = template:gsub("{{.-}}", version)
  local probe = vim.system({ "curl", "-sSLI", "--max-time", "20", "-o", "/dev/null", "-w", "%{http_code}", url }):wait()
  if probe.code ~= 0 or (probe.stdout ~= "404" and probe.stdout ~= "410") then
    return
  end
  local latest = vim.system({ "curl", "-fsSL", "--max-time", "30", prefix .. "latest.txt" }):wait()
  assert(latest.code == 0, latest.stderr)
  local file = vim.trim(latest.stdout)
  local release =
    assert(file:match("^jdt%-language%-server%-(%d+%.%d+%.%d+)%-%d+%.tar%.gz$"), "Invalid Eclipse snapshot")
  print("Expired JDTLS snapshot, using Eclipse " .. file)
  source.id = source.id:gsub("@v[%d.]+$", "@v" .. release)
  for _, download in ipairs(downloads) do
    download.files["jdtls.tar.gz"] = prefix .. file
  end
end

for _, name in ipairs(tools) do
  local pkg = registry.get_package(name)
  if name == "jdtls" and (action == "update" or not pkg:is_installed()) then
    resolve_java(pkg)
  end
  local installed = pkg:get_installed_version()
  local newer = action == "update" and installed and vim.version.lt(installed, pkg:get_latest_version())
  if not pkg:is_installed() or newer then
    print("Installing " .. name)
    local done, success, reason = false, false, nil
    pkg:install({}, function(ok, err)
      success, reason, done = ok, err, true
    end)
    assert(
      vim.wait(600000, function()
        return done
      end, 100),
      "Timed out installing " .. name
    )
    assert(success, name .. " installation failed: " .. tostring(reason) .. " (see :MasonLog)")
  end
end
check()
