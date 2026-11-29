local M = {}
local s = { buf = nil, win = nil, timer = nil, tick = 0, closing = false }

local function data()
  local p = vim.fn.system({ "bash", "-lc", "ps -C ollama -o pid=,pcpu=,pmem=,rss=,etime=,args= 2>/dev/null" })
  local j = vim.fn.system({ "curl", "-fsS", "--max-time", "1", "http://127.0.0.1:11434/api/ps" })
  if vim.v.shell_error ~= 0 then j = "" end
  return p, j
end

local function render()
  if not s.buf or not vim.api.nvim_buf_is_valid(s.buf) then return end
  local p, j = data()
  s.tick = s.tick + 1
  local pulse = ({ "|", "/", "-", "\\" })[(s.tick - 1) % 4 + 1]
  local out = { " Ollama monitor (read-only)", " ------------------------------", string.format(" Refresh %s %s", pulse, vim.fn.strftime("%H:%M:%S")), " Process:" }
  if p == "" then
    table.insert(out, "   Ollama is not running")
  else
    for line in p:gmatch("[^\r\n]+") do table.insert(out, "   " .. line) end
  end
  table.insert(out, "")
  table.insert(out, " Loaded models:")
  local ok, decoded = pcall(vim.json.decode, j)
  if ok and decoded and decoded.models and #decoded.models > 0 then
    for _, m in ipairs(decoded.models) do
      table.insert(out, string.format("   %s  size=%s  vram=%s", m.name or "?", m.size or "?", m.size_vram or "?"))
    end
  else
    table.insert(out, "   No model loaded")
  end
  table.insert(out, "")
  table.insert(out, " Refresh: every 1s | q / Esc: close")
  vim.bo[s.buf].modifiable = true
  vim.api.nvim_buf_set_lines(s.buf, 0, -1, false, out)
  vim.bo[s.buf].modifiable = false
end

function M.close()
  if s.closing then return end
  s.closing = true
  if s.timer then s.timer:stop(); s.timer:close(); s.timer = nil end
  if s.win and vim.api.nvim_win_is_valid(s.win) then vim.api.nvim_win_close(s.win, true) end
  s.win, s.buf = nil, nil
  s.closing = false
end

function M.toggle()
  if s.win and vim.api.nvim_win_is_valid(s.win) then M.close(); return end
  s.buf = vim.api.nvim_create_buf(false, true)
  vim.bo[s.buf].bufhidden = "wipe"
  vim.bo[s.buf].filetype = "ollama-status"
  local w = math.min(110, math.floor(vim.o.columns * 0.8))
  local h = math.min(24, math.floor(vim.o.lines * 0.65))
  s.win = vim.api.nvim_open_win(s.buf, true, {
    relative = "editor", row = math.floor((vim.o.lines - h) / 2),
    col = math.floor((vim.o.columns - w) / 2), width = w, height = h,
    style = "minimal", border = "rounded", title = " Ollama ", title_pos = "center",
  })
  vim.keymap.set("n", "q", M.close, { buffer = s.buf, silent = true })
  vim.keymap.set("n", "<Esc>", M.close, { buffer = s.buf, silent = true })
  vim.api.nvim_create_autocmd("WinLeave", { buffer = s.buf, once = true, callback = function() vim.schedule(M.close) end })
  render()
  s.timer = vim.uv.new_timer()
  s.timer:start(1000, 1000, vim.schedule_wrap(function()
    if s.win and vim.api.nvim_win_is_valid(s.win) then render() else M.close() end
  end))
end

vim.api.nvim_create_user_command("OllamaStatus", M.toggle, { desc = "Show Ollama resource monitor" })
return M
