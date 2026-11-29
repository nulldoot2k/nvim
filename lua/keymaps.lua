local M = {}
local map = vim.keymap.set
local function visible_chat_window()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    if ft == "codecompanion" or ft == "codecompanion_chat_input" then return win end
  end
end

local function quit_or_close_chat()
  local current_ft = vim.bo.filetype
  if current_ft == "codecompanion" or current_ft == "codecompanion_chat_input" then
    local ok, chat = pcall(require, "codecompanion.interactions.chat")
    if ok and chat.is_visible() then chat.last_chat().ui:hide() else vim.cmd("quit") end
    return
  end
  if current_ft == "neo-tree" or current_ft == "neo-tree-popup" then
    vim.cmd("Neotree close")
    return
  end
  if visible_chat_window() then
    vim.cmd("bdelete")
    return
  end
  if #vim.fn.getbufinfo({ buflisted = 1 }) <= 1 then vim.cmd("qa") else vim.cmd("quit") end
end
map("n", "q", quit_or_close_chat, { desc = "Close chat or quit window" })
M.quit_or_close_chat = quit_or_close_chat

local silent = { noremap = true, silent = true }

-- Window navigation and resizing
map("n", "<C-h>", "<C-w>h", { desc = "Move to the left window" })
local console = {
  items = {},
  current = 1,
  next_id = 1,
  win = nil,
  editor_win = nil,
  editor_height = nil,
  height = 15,
  expanded = false,
  hit = {},
}
local current_terminal
local setup_console_controls
local create_terminal_item

local function set_outer_tmux_terminal_focus(active)
  if not vim.env.TMUX or vim.fn.executable("tmux") ~= 1 then return end
  vim.fn.jobstart({ "tmux", "set-option", "-p", "@nvim_terminal", active and "1" or "0" }, {
    detach = true,
  })
end

local function close_console()
  set_outer_tmux_terminal_focus(false)
  if vim.fn.mode() == "t" then
    vim.cmd("stopinsert")
  end
  if console.expanded and console.editor_win and vim.api.nvim_win_is_valid(console.editor_win) and console.editor_height then
    vim.api.nvim_win_set_height(console.editor_win, console.editor_height)
  end
  if console.win and vim.api.nvim_win_is_valid(console.win) then
    vim.api.nvim_win_close(console.win, true)
  end
  console.win = nil
  console.editor_win = nil
  console.editor_height = nil
  console.expanded = false
end

local function remove_terminal_item(item, stop_job)
  local index
  for i, candidate in ipairs(console.items) do
    if candidate == item then
      index = i
      break
    end
  end
  if not index then return end

  if stop_job and item.job and item.job > 0 and vim.fn.jobwait({ item.job }, 0)[1] == -1 then
    vim.fn.jobstop(item.job)
  end
  if item.tmux_socket then
    vim.fn.jobstart({ "tmux", "-L", item.tmux_socket, "kill-server" }, { detach = true })
  end

  local was_current = console.current == index
  if was_current and #console.items > 1 and console.win and vim.api.nvim_win_is_valid(console.win) then
    local replacement_index = index < #console.items and index + 1 or index - 1
    local replacement = console.items[replacement_index]
    if replacement and vim.api.nvim_buf_is_valid(replacement.buf) then
      vim.api.nvim_win_set_buf(console.win, replacement.buf)
    end
  end

  if vim.api.nvim_buf_is_valid(item.buf) then
    vim.api.nvim_buf_delete(item.buf, { force = true })
  end
  table.remove(console.items, index)

  if #console.items == 0 then
    console.next_id = 1
    close_console()
    return
  end
  if index < console.current then console.current = console.current - 1 end
  console.current = math.min(console.current, #console.items)

  if was_current and console.win and vim.api.nvim_win_is_valid(console.win) then
    local next_item = console.items[console.current]
    if next_item and vim.api.nvim_buf_is_valid(next_item.buf) then
      vim.api.nvim_win_set_buf(console.win, next_item.buf)
      setup_console_controls()
      vim.cmd("startinsert")
    end
  end
end

local function close_current_terminal()
  local item = current_terminal()
  if item then remove_terminal_item(item, true) else close_console() end
end

local function close_all_terminals()
  for _, item in ipairs(console.items) do
    if item.job and item.job > 0 and vim.fn.jobwait({ item.job }, 0)[1] == -1 then
      vim.fn.jobstop(item.job)
    end
    if item.tmux_socket then
      vim.fn.jobstart({ "tmux", "-L", item.tmux_socket, "kill-server" }, { detach = true })
    end
    if vim.api.nvim_buf_is_valid(item.buf) then
      vim.api.nvim_buf_delete(item.buf, { force = true })
    end
  end
  console.items = {}
  console.current = 1
  console.next_id = 1
  close_console()
end

current_terminal = function()
  return console.items[console.current]
end

local function next_terminal_id()
  local used = {}
  for _, item in ipairs(console.items) do
    used[item.id] = true
  end
  local id = 1
  while used[id] do id = id + 1 end
  return id
end

local function sort_terminal_items()
  table.sort(console.items, function(a, b) return a.id < b.id end)
end

local function toggle_console_size()
  if not console.win or not vim.api.nvim_win_is_valid(console.win) then return end
  if console.expanded then
    if console.editor_win and vim.api.nvim_win_is_valid(console.editor_win) and console.editor_height then
      vim.api.nvim_win_set_height(console.editor_win, console.editor_height)
    end
    vim.api.nvim_win_set_height(console.win, console.height)
    console.expanded = false
  else
    console.height = vim.api.nvim_win_get_height(console.win)
    if console.editor_win and vim.api.nvim_win_is_valid(console.editor_win) then
      console.editor_height = vim.api.nvim_win_get_height(console.editor_win)
      vim.api.nvim_win_set_height(console.editor_win, 1)
    end
    vim.api.nvim_set_current_win(console.win)
    vim.cmd("resize")
    console.expanded = true
  end
end

local function console_mouse_button()
  local mouse = vim.fn.getmousepos()
  if not console.win or not vim.api.nvim_win_is_valid(console.win) then return end
  local screen_pos = vim.fn.win_screenpos(console.win)
  local left = screen_pos[2]
  local top = screen_pos[1]
  local width = vim.api.nvim_win_get_width(console.win)
  -- Use screen coordinates: wincol/winrow are inconsistent for winbar clicks
  -- while a terminal buffer is in Terminal mode.
  if mouse.screencol < left or mouse.screencol >= left + width then return end
  if mouse.screenrow > top + 1 then return end
  local col = mouse.screencol - left + 1
  local hit = console.hit
  if col >= hit.close_start and col <= hit.close_end then
    close_current_terminal()
  elseif col >= hit.zoom_start and col <= hit.zoom_end then
    toggle_console_size()
  elseif col >= hit.plus_start and col <= hit.plus_end then
    vim.schedule(function()
      if not console.win or not vim.api.nvim_win_is_valid(console.win) then return end
      local item = create_terminal_item()
      vim.api.nvim_win_set_buf(console.win, item.buf)
      setup_console_controls()
      vim.cmd("startinsert")
    end)
  else
    for index, range in ipairs(hit.tabs or {}) do
      if col >= range.start and col <= range.finish then
        console.current = index
        vim.api.nvim_win_set_buf(console.win, console.items[index].buf)
        setup_console_controls()
        return
      end
    end
  end
end

local function add_hit_range(hit, name, start_col, text)
  local finish = start_col + vim.fn.strdisplaywidth(text) - 1
  hit[name .. "_start"] = start_col
  hit[name .. "_end"] = finish
  return finish + 1
end

local function build_console_hit_ranges(width, tabs)
  local hit = { tabs = {} }
  local tab_text = table.concat(tabs, " ")
  local right_text = " " .. tab_text .. " [+] [↕] [×] "
  local cursor = width - vim.fn.strdisplaywidth(right_text) + 1

  for index, text in ipairs(tabs) do
    local finish = cursor + vim.fn.strdisplaywidth(text) - 1
    hit.tabs[index] = { start = cursor, finish = finish }
    cursor = finish + 1
    if index < #tabs then cursor = cursor + 1 end
  end

  cursor = add_hit_range(hit, "plus", cursor, " [+]")
  cursor = add_hit_range(hit, "zoom", cursor, " [↕]")
  add_hit_range(hit, "close", cursor, " [×] ")
  return hit
end

setup_console_controls = function()
  local item = current_terminal()
  if not console.win or not item then return end
  vim.wo[console.win].number = false
  vim.wo[console.win].relativenumber = false
  vim.wo[console.win].signcolumn = "no"
  local tabs = {}
  for index, terminal in ipairs(console.items) do
    local marker = tostring(terminal.id) .. (terminal.dead and "!" or "")
    table.insert(tabs, (index == console.current and "[" or " ") .. marker .. (index == console.current and "]" or " "))
  end
  local width = vim.api.nvim_win_get_width(console.win)
  console.hit = build_console_hit_ranges(width, tabs)
  local clickable_tabs = {}
  for index, text in ipairs(tabs) do
    local tab_handler = "CodeConsoleTab" .. index
    _G[tab_handler] = function()
      if not console.items[index] or not console.win or not vim.api.nvim_win_is_valid(console.win) then return end
      console.current = index
      vim.api.nvim_win_set_buf(console.win, console.items[index].buf)
      setup_console_controls()
      vim.cmd("startinsert")
    end
    table.insert(clickable_tabs, "%@v:lua." .. tab_handler .. "@ " .. text .. " %T")
  end
  vim.wo[console.win].winbar = " TERMINAL %= "
    .. table.concat(clickable_tabs, " ")
    .. "  %@v:lua.CodeConsoleNew@ [+] %T"
    .. "  %@v:lua.CodeConsoleZoom@ [↕] %T"
    .. "  %@v:lua.CodeConsoleClose@ [×] %T  "
    .. "%@v:lua.CodeConsoleCloseAll@ [×all] %T  "
  local opts = { buffer = item.buf, silent = true, noremap = true }
  vim.keymap.set("n", "<C-]>", toggle_console_size, vim.tbl_extend("force", opts, {
    desc = "Expand or shrink terminal",
  }))
  vim.keymap.set("t", "<C-]>", function()
    toggle_console_size()
    vim.cmd("startinsert")
  end, vim.tbl_extend("force", opts, {
    desc = "Expand or shrink terminal from Terminal mode",
  }))
  vim.keymap.set("n", "<C-x>", close_current_terminal, vim.tbl_extend("force", opts, {
    desc = "Close current terminal",
  }))
end

create_terminal_item = function()
  local item = {
    id = next_terminal_id(),
    buf = vim.api.nvim_create_buf(false, true),
    dead = false,
  }
  vim.bo[item.buf].bufhidden = "hide"
  table.insert(console.items, item)
  sort_terminal_items()
  for index, candidate in ipairs(console.items) do
    if candidate == item then
      console.current = index
      break
    end
  end
  vim.api.nvim_buf_call(item.buf, function()
    local tmux_socket = "nvim-console-" .. item.id
    local has_tmux = vim.fn.executable("tmux") == 1
    local terminal_command = has_tmux
      and { "tmux", "-L", tmux_socket, "new-session", "-A", "-s", tmux_socket }
      or vim.o.shell
    item.tmux_socket = has_tmux and tmux_socket or nil
    item.job = vim.fn.termopen(terminal_command, {
      cwd = vim.fn.getcwd(),
      on_exit = function()
        item.dead = true
        vim.schedule(function()
            remove_terminal_item(item, false)
        end)
      end,
    })
  end)
  if item.tmux_socket then
    vim.defer_fn(function()
      if not item.dead then
        vim.fn.jobstart({ "tmux", "-L", item.tmux_socket, "set-option", "-g", "status", "off" }, {
          detach = true,
        })
      end
    end, 100)
  end
  return item
end

local function find_console_panel()
  local function usable(win)
    if not vim.api.nvim_win_is_valid(win) then return false end
    if vim.api.nvim_win_get_config(win).relative ~= "" then return false end
    local buf = vim.api.nvim_win_get_buf(win)
    local ft = vim.bo[buf].filetype
    return ft ~= "neo-tree"
      and ft ~= "neo-tree-popup"
      and ft ~= "codecompanion"
      and ft ~= "codecompanion_chat_input"
      and vim.bo[buf].buftype ~= "terminal"
  end

  if usable(vim.api.nvim_get_current_win()) then
    return vim.api.nvim_get_current_win()
  end
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if usable(win) then return win end
  end
end

local function toggle_console()
  -- The console is a real split inside the current editor panel. It never
  -- becomes a split under Neo-tree or CodeCompanion.
  if console.win and vim.api.nvim_win_is_valid(console.win) then
    close_console()
    return
  end

  local editor_win = find_console_panel()
  if not editor_win then return end

  vim.api.nvim_set_current_win(editor_win)
  vim.cmd("belowright split")
  console.win = vim.api.nvim_get_current_win()
  console.editor_win = editor_win
  vim.cmd("resize " .. console.height)

  local item = current_terminal()
  if not item or item.dead or not vim.api.nvim_buf_is_valid(item.buf) then
    item = create_terminal_item()
  end
  vim.api.nvim_win_set_buf(console.win, item.buf)
  set_outer_tmux_terminal_focus(true)
  setup_console_controls()
  vim.cmd("startinsert")
end

local function new_console_terminal()
  if not console.win or not vim.api.nvim_win_is_valid(console.win) then
    toggle_console()
    return
  end
  local item = create_terminal_item()
  set_outer_tmux_terminal_focus(true)
  vim.api.nvim_win_set_buf(console.win, item.buf)
  setup_console_controls()
  vim.cmd("startinsert")
end

-- Winbar click targets are handled by statusline click callbacks. This keeps
-- the buttons usable even while the terminal job is in Terminal mode.
_G.CodeConsoleTab = function(minwid)
  local index = tonumber(minwid)
  if not index or not console.items[index] or not console.win or not vim.api.nvim_win_is_valid(console.win) then return end
  console.current = index
  set_outer_tmux_terminal_focus(true)
  vim.api.nvim_win_set_buf(console.win, console.items[index].buf)
  setup_console_controls()
  vim.cmd("startinsert")
end
_G.CodeConsoleNew = function()
  new_console_terminal()
end
_G.CodeConsoleZoom = function()
  toggle_console_size()
end
_G.CodeConsoleClose = function()
  close_current_terminal()
end
_G.CodeConsoleCloseAll = function()
  close_all_terminals()
end

vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
  group = vim.api.nvim_create_augroup("NvimTerminalTmuxFocus", { clear = true }),
  callback = function()
    if console.win and vim.api.nvim_win_is_valid(console.win)
      and vim.api.nvim_get_current_win() == console.win
      and vim.bo.buftype == "terminal" then
      set_outer_tmux_terminal_focus(true)
    else
      set_outer_tmux_terminal_focus(false)
    end
  end,
})
vim.api.nvim_create_autocmd("VimLeavePre", {
  group = vim.api.nvim_create_augroup("NvimTerminalTmuxCleanup", { clear = true }),
  callback = function() set_outer_tmux_terminal_focus(false) end,
})

local toggle_terminal_key = function()
  vim.schedule(toggle_console)
end
map("n", "<C-j>", toggle_terminal_key, { desc = "Toggle bottom terminal" })
map("n", "<leader>tn", new_console_terminal, { desc = "New terminal session" })
map("n", "<leader>tA", close_all_terminals, { desc = "Close all terminal sessions" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to the upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to the right window" })
map("n", "<S-h>", "<cmd>vertical resize -2<CR>", silent)
map("n", "<S-j>", "<cmd>resize -2<CR>", silent)
map("n", "<S-k>", "<cmd>resize +2<CR>", silent)
map("n", "<S-l>", "<cmd>vertical resize +2<CR>", silent)
map("n", "|", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "H", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "J", "<cmd>resize -2<CR>", { desc = "Decrease window height" })
map("n", "K", "<cmd>resize +2<CR>", { desc = "Increase window height" })
map("n", "L", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })
map("n", "\\", "<cmd>split<CR>", { desc = "Horizontal split" })

-- Editing and buffers
map("i", "jk", "<Esc>", silent)
map("i", "kj", "<Esc>", silent)
map("n", "u", "<cmd>undo<CR>", { desc = "Undo" })
map("n", "r", "<cmd>redo<CR>", { desc = "Redo" })
map("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Write buffer" })
map("n", "<leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>qq", "<cmd>qa<CR>", { desc = "Quit all Neovim" })
map("n", "<leader>rr", function()
  package.loaded["options"] = nil
  package.loaded["keymaps"] = nil
  require("options")
  require("keymaps")
  vim.notify("Neovim options and keymaps reloaded", vim.log.levels.INFO)
end, { desc = "Reload options and keymaps" })

-- Telescope
map("n", "<C-p>", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
map("n", "<leader>tg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })
map("n", "<leader>tc", "<cmd>Telescope git_commits<CR>", { desc = "Git commits" })
map("n", "<leader>tb", "<cmd>Telescope git_branches<CR>", { desc = "Git branches" })
map("n", "<leader>ts", "<cmd>Telescope git_status<CR>", { desc = "Git status" })
map("n", "<leader>tf", "<cmd>Telescope git_files<CR>", { desc = "Git files" })

-- File tree
local function tree_line_for_path(state, path)
  if not state or not state.tree or not path or path == "" or path:match("^term://") then return nil end
  local node, line = state and state.tree and state.tree:get_node(path)
  if state and state.tree and not line then
    local target = vim.fn.fnamemodify(path, ":p")
    for id in pairs(state.tree.nodes.by_id) do
      if vim.fn.fnamemodify(id, ":p") == target then
        node, line = state.tree:get_node(id)
        break
      end
    end
  end
  return node, line
end

local function focus_tree_path(win, path)
  if not path or path == "" or path:match("^term://") or not vim.api.nvim_win_is_valid(win) then return false end
  local state = require("neo-tree.sources.manager").get_state_for_window()
  local node, line = tree_line_for_path(state, path)
  if node and line then
    vim.api.nvim_set_current_win(win)
    vim.api.nvim_win_set_cursor(win, { line, 0 })
    return true
  end
  return false
end

local function toggle_tree()
  local current_ft = vim.bo.filetype
  local current_path = vim.api.nvim_buf_get_name(0)
  local in_terminal = vim.bo.buftype == "terminal" or current_ft == "toggleterm"
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    if ft == "neo-tree" or ft == "neo-tree-popup" then
      if current_ft == "neo-tree" or current_ft == "neo-tree-popup" then
        vim.cmd("Neotree close")
      elseif in_terminal then
        -- A terminal buffer is a session, not a filesystem path. Focus the
        -- existing tree without asking Neo-tree to reveal term://... paths.
        vim.api.nvim_set_current_win(win)
      else
        vim.api.nvim_set_current_win(win)
        if not focus_tree_path(win, current_path) then
          require("neo-tree.command").execute({
            action = "focus",
            source = "filesystem",
            position = "left",
            reveal_file = current_path,
            reveal_force_cwd = true,
          })
        end
      end
      return
    end
  end
  vim.cmd("Neotree filesystem reveal left")
end
map("n", "<C-b>", toggle_tree, { desc = "Toggle file tree" })
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("NeoTreeToggleKey", { clear = true }),
  pattern = { "neo-tree", "neo-tree-popup" },
  callback = function(args)
    vim.keymap.set("n", "<C-j>", toggle_terminal_key, {
      buffer = args.buf,
      silent = true,
      desc = "Toggle bottom terminal",
    })
    vim.keymap.set("n", "<C-b>", toggle_tree, {
      buffer = args.buf,
      silent = true,
      desc = "Toggle file tree",
    })
    if vim.bo[args.buf].filetype == "neo-tree" then
      vim.keymap.set("n", "q", "<cmd>Neotree close<CR>", {
        buffer = args.buf,
        silent = true,
        nowait = true,
        desc = "Close file tree",
      })
    end
  end,
})

local function create_file_in_current_directory()
  local source_win = vim.api.nvim_get_current_win()
  local source_buf = vim.api.nvim_get_current_buf()
  local source_cursor = vim.api.nvim_win_get_cursor(source_win)
  local source_ft = vim.bo[source_buf].filetype
  local source_path = vim.api.nvim_buf_get_name(source_buf)
  local source_node_id
  local directory = vim.fn.getcwd()
  if source_ft == "neo-tree" then
    local state = require("neo-tree.sources.manager").get_state_for_window()
    local node = state and state.tree and state.tree:get_node()
    source_node_id = node and node:get_id()
    directory = node and node:get_id() or (state and state.path) or directory
    if not node or node.type ~= "directory" then
      directory = vim.fn.fnamemodify(directory, ":h")
    end
  else
    local current = vim.api.nvim_buf_get_name(source_buf)
    if current ~= "" then directory = vim.fn.fnamemodify(current, ":h") end
  end

  local existing_tree_win
  for _, candidate in ipairs(vim.api.nvim_list_wins()) do
    local candidate_buf = vim.api.nvim_win_get_buf(candidate)
    if vim.bo[candidate_buf].filetype == "neo-tree" then
      existing_tree_win = candidate
      break
    end
  end
  if existing_tree_win then
    vim.api.nvim_set_current_win(existing_tree_win)
  else
    vim.cmd("Neotree filesystem reveal left focus")
  end
  vim.schedule(function()
    local win = vim.api.nvim_get_current_win()
    local tree_buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[tree_buf].filetype ~= "neo-tree" then return end
    if vim.b[tree_buf].neo_tree_create_input_active then return end
    vim.b[tree_buf].neo_tree_create_input_active = true

    local state = require("neo-tree.sources.manager").get_state_for_window()
    local directory_node = state and state.tree and state.tree:get_node(directory)
    if not state or not state.tree or not directory_node then
      vim.b[tree_buf].neo_tree_create_input_active = false
      return
    end

    local children = state and state.tree and state.tree:get_nodes(directory) or {}
    local insert_at = #children + 1
    for index, child in ipairs(children) do
      if child.type ~= "directory" and child.type ~= "message" then
        insert_at = index
        break
      end
    end

    local NuiTree = require("nui.tree")
    local temporary_id = "__neo_tree_create_input__"
      .. tostring(vim.loop.hrtime())
    local temporary_node = NuiTree.Node({
      id = temporary_id,
      name = "",
      type = "message",
      level = (directory_node.level or 0) + 1,
      is_last_child = false,
    })
    state.tree:add_node(temporary_node, directory)
    local child_ids = directory_node._child_ids
    for index = #child_ids, 1, -1 do
      if child_ids[index] == temporary_id then
        table.remove(child_ids, index)
        break
      end
    end
    table.insert(child_ids, insert_at, temporary_id)
    state.tree:_relink_node(directory_node)
    require("neo-tree.ui.renderer").redraw(state)

    local _, input_line = state.tree:get_node(temporary_id)
    local input_row = math.max(0, (input_line or 1) - 1)
    local input_col = 2 * ((directory_node and directory_node.level or 0) + 1) + 1
    if input_line then
      -- Keep the tree selection on the temporary input node. Otherwise the
      -- old numeric line points at the next file after the redraw.
      vim.api.nvim_win_set_cursor(win, { input_line, input_col })
    end

    local cleaned = false
    local submitted = false
    local function cleanup_input_row()
      if cleaned then return end
      cleaned = true
      vim.b[tree_buf].neo_tree_create_input_active = false
      if state.tree:get_node(temporary_id) then
        pcall(state.tree.remove_node, state.tree, temporary_id)
        require("neo-tree.ui.renderer").redraw(state)
      end
      if not submitted then
        if source_ft == "neo-tree" then
          -- The request started in Tree: remain in Tree after cancellation.
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_set_current_win(win)
          end
        elseif source_path ~= "" and vim.api.nvim_win_is_valid(source_win) then
          -- Restore only a real file buffer; never return to a blank [No Name]
          -- buffer created by a dashboard/start screen.
          local restore_id = source_path
          local _, restore_line = tree_line_for_path(state, restore_id)
          if restore_line and vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_set_cursor(win, { restore_line, 0 })
          end
          vim.api.nvim_set_current_win(source_win)
          if vim.api.nvim_buf_is_valid(source_buf) then
            pcall(vim.api.nvim_win_set_cursor, source_win, source_cursor)
          end
        end
      end
    end

    local tree_width = vim.api.nvim_win_get_width(win)
    local input_width = math.max(12, math.min(22, tree_width - 6))
    local popup_options = require("neo-tree.ui.popups").popup_options("", 1, {
      relative = "win",
      position = { row = input_row, col = input_col },
      size = { width = input_width, height = 1 },
      border = { style = "none" },
      win_options = {
        winhighlight = "Normal:NeoTreeFloatNormal,NormalNC:NeoTreeFloatNormal,CursorLine:NeoTreeCursorLine",
        cursorline = true,
      },
    })
    local input = require("nui.input")(popup_options, {
      -- Keep an obvious file icon while the name is still empty.
      prompt = " ",
      default_value = "",
      on_submit = function(name)
        if not name or name == "" then
          cleanup_input_row()
          return
        end
        submitted = true
        cleanup_input_row()
        local is_directory = name:sub(-1) == "/"
        local clean_name = name:gsub("/+$", "")
        if clean_name == "" then
          vim.notify("A file or directory name is required", vim.log.levels.WARN)
          return
        end

        local path = vim.fn.fnamemodify(directory .. "/" .. clean_name, ":p")
        if vim.fn.filereadable(path) == 1 or vim.fn.isdirectory(path) == 1 then
          vim.notify("Already exists: " .. path, vim.log.levels.WARN)
          return
        end

        if is_directory then
          -- A trailing slash means “create a directory”, matching Neo-tree and
          -- VS Code. Never call writefile() on a directory.
          if vim.fn.mkdir(path, "p") == 0 then
            vim.notify("Could not create directory: " .. path, vim.log.levels.ERROR)
            return
          end
        else
          vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
          if vim.fn.writefile({}, path) ~= 0 then
            vim.notify("Could not create file: " .. path, vim.log.levels.ERROR)
            return
          end
        end

        require("neo-tree.sources.manager").refresh("filesystem")
        if not is_directory then
          vim.cmd("edit " .. vim.fn.fnameescape(path))
        end
      end
    })
    require("neo-tree.ui.inputs").show_input(input, cleanup_input_row)

    -- Handle cancellation explicitly so Esc cannot leave the Nui popup focused
    -- after its temporary tree node has been removed.
    local function cancel_input()
      if input then pcall(input.unmount, input) end
      cleanup_input_row()
    end
    input:map("i", "<Esc>", function()
      vim.cmd("stopinsert")
      cancel_input()
    end, { noremap = true })
    input:map("n", "<Esc>", cancel_input, { noremap = true })
  end)
end
map("n", "<C-n>", create_file_in_current_directory, { desc = "Create file here" })
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("NeoTreeCreateFileKey", { clear = true }),
  pattern = "neo-tree",
  callback = function(args)
    -- Neo-tree's default `a` command opens its own prompt. Make it identical
    -- to Ctrl-n so both keys use the inline tree input.
    vim.keymap.set("n", "a", create_file_in_current_directory, {
      buffer = args.buf,
      silent = true,
      desc = "Create file here",
    })
    vim.keymap.set("n", "<C-n>", create_file_in_current_directory, {
      buffer = args.buf,
      silent = true,
      desc = "Create file here",
    })
  end,
})
map("n", "<leader>bf", "<cmd>Neotree buffers reveal float<CR>", { desc = "Buffer tree" })

-- Diagnostics and LSP
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics list" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
  callback = function(event)
    vim.bo[event.buf].omnifunc = "v:lua.vim.lsp.omnifunc"
    local opts = { buffer = event.buf, silent = true }
    map("n", "gh", function()
      local clients = vim.lsp.get_clients({ bufnr = event.buf })
      for _, client in ipairs(clients) do
        if client:supports_method("textDocument/hover", event.buf) then
          vim.lsp.buf.hover()
          return
        end
      end
      vim.notify("No LSP server supports hover for this buffer", vim.log.levels.INFO)
    end, opts)
    map("n", "gi", vim.lsp.buf.implementation, opts)
    map("n", "<leader>k", vim.lsp.buf.signature_help, opts)
    map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts)
    map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts)
    map("n", "<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    map("n", "<leader>D", vim.lsp.buf.type_definition, opts)
    map("n", "<leader>rn", function()
      if vim.fn.expand("<cword>") == "" then
        vim.notify("Con tro chua dung tren symbol", vim.log.levels.INFO)
        return
      end
      vim.lsp.buf.rename()
    end, opts)
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
    map("n", "<leader>f", function()
      local ok, conform = pcall(require, "conform")
      if ok then
        conform.format({ async = true, lsp_format = "fallback" })
      else
        vim.lsp.buf.format({ async = true })
      end
    end, opts)
  end,
})

-- Aerial outline
map("n", "<leader>am", "<cmd>AerialToggle!<CR>", { desc = "Toggle outline" })

-- ToggleTerm
-- Ctrl-j is the VS Code-style bottom console toggle.
map("n", "<F5>", toggle_console, { desc = "Toggle bottom terminal" })

vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("TerminalKeymaps", { clear = true }),
  pattern = "term://*",
  callback = function(event)
    local opts = { buffer = event.buf, silent = true }
    map("t", "<Esc>", [[<C-\><C-n>]], opts)
    map("t", "<C-]>", function()
      toggle_console_size()
      vim.cmd("startinsert")
    end, opts)
  end,
})

function M.aerial_on_attach(bufnr)
  local opts = { buffer = bufnr, silent = true }
  map("n", "{", "<cmd>AerialPrev<CR>", opts)
  map("n", "}", "<cmd>AerialNext<CR>", opts)
end

return M
