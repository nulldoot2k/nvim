local M = {}
local state = vim.fn.stdpath("state") .. "/ollama-nvim"
local clients = state .. "/clients"
local client = clients .. "/" .. vim.fn.getpid()
local server = state .. "/server.pid"
local registered = false

local function alive(pid)
  return pid and tonumber(pid) and vim.loop.kill(tonumber(pid), 0)
end

local function ready()
  vim.fn.system({ "curl", "-fsS", "--max-time", "1", "http://127.0.0.1:11434/api/tags" })
  return vim.v.shell_error == 0
end

local function clean()
  vim.fn.mkdir(clients, "p")
  for _, file in ipairs(vim.fn.glob(clients .. "/*", false, true)) do
    if not alive(vim.fn.fnamemodify(file, ":t")) then vim.fn.delete(file) end
  end
end

function M.ensure()
  if registered then return true end
  clean()
  if not ready() then
    local job = vim.fn.jobstart({ "ollama", "serve" }, { detach = true })
    if job <= 0 then
      vim.notify("Could not start Ollama", vim.log.levels.ERROR)
      return false
    end
    local pid = vim.fn.jobpid(job)
    vim.fn.mkdir(state, "p")
    if pid > 0 then vim.fn.writefile({ tostring(pid) }, server) end
    vim.wait(5000, ready, 100)
  end
  if not ready() then
    vim.notify("Ollama is not ready at 127.0.0.1:11434", vim.log.levels.ERROR)
    return false
  end
  vim.fn.writefile({ tostring(vim.fn.getpid()) }, client)
  registered = true
  return true
end

local function unregister()
  if not registered then return end
  vim.fn.delete(client)
  registered = false
  clean()
  if #vim.fn.glob(clients .. "/*", false, true) == 0 and vim.fn.filereadable(server) == 1 then
    local pid = tonumber(vim.fn.readfile(server)[1])
    if alive(pid) then vim.loop.kill(pid, 15) end
    vim.fn.delete(server)
  end
end

function M.setup()
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = vim.api.nvim_create_augroup("OllamaLifecycle", { clear = true }),
    callback = unregister,
  })
end

return M
