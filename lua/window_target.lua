local M = {}

local excluded_filetypes = {
  alpha = true,
  ["neo-tree"] = true,
  ["neo-tree-popup"] = true,
  codecompanion = true,
  codecompanion_chat_input = true,
}

local function is_editor_window(win)
  if not vim.api.nvim_win_is_valid(win) then return false end
  if vim.api.nvim_win_get_config(win).relative ~= "" then return false end
  local buf = vim.api.nvim_win_get_buf(win)
  if vim.bo[buf].buftype ~= "" then return false end
  return not excluded_filetypes[vim.bo[buf].filetype]
end

function M.find()
  local current = vim.api.nvim_get_current_win()
  if is_editor_window(current) then return current end

  local fallback
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if is_editor_window(win) then
      fallback = fallback or win
      if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)) ~= "" then
        return win
      end
    end
  end
  return fallback
end

function M.focus()
  local win = M.find()
  if win then vim.api.nvim_set_current_win(win) end
  return win
end

function M.edit_buffer(bufnr)
  local win = M.focus()
  if win then
    vim.api.nvim_set_current_buf(bufnr)
  else
    vim.cmd("buffer " .. tostring(bufnr))
  end
end

function M.edit_path(path)
  local win = M.focus()
  if win then
    vim.cmd("keepalt edit " .. vim.fn.fnameescape(path))
  else
    vim.cmd("edit " .. vim.fn.fnameescape(path))
  end
end

return M
