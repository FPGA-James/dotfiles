-- =============================================================================
-- lua/plugins/md-agenda.lua
-- md-agenda.nvim — Markdown time/task management, org-agenda-inspired
--
-- Source location (local):
--   ~/.config/nvim/pack/local/opt/md-agenda.nvim/
--
-- To install (run once in your shell):
--   git clone --depth 1 https://github.com/zenarvus/md-agenda.nvim \
--     ~/.config/nvim/pack/local/opt/md-agenda.nvim
--
-- Requires ripgrep (`rg`) on $PATH.
--
-- CheckTask/CancelTask are buffer-local commands the plugin only creates
-- inside filetype=markdown buffers — the keymaps below are global, matching
-- the plugin's own README example, but only resolve in a markdown buffer.
-- =============================================================================

vim.cmd.packadd("md-agenda.nvim")

require("md-agenda").setup({
  agendaFiles = {
    "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/ai_vault",
  },
  logbookFolding = true,
})
vim.o.foldmethod = "marker"

local map = vim.keymap.set
map("n", "<leader>av", "<cmd>AgendaView<CR>",      { desc = "Agenda view" })
map("n", "<leader>ad", "<cmd>AgendaDashboard<CR>", { desc = "Agenda dashboard" })
map("n", "<leader>ah", "<cmd>HabitView<CR>",       { desc = "Habit view" })
map("n", "<leader>ac", "<cmd>CheckTask<CR>",       { desc = "Check task" })
map("n", "<leader>ax", "<cmd>CancelTask<CR>",      { desc = "Cancel task" })
map("n", "<leader>as", "<cmd>TaskScheduled<CR>",   { desc = "Schedule task" })
map("n", "<leader>au", "<cmd>TaskDeadline<CR>",    { desc = "Set task deadline" })

-- ── New task ──────────────────────────────────────────────────────────────
-- md-agenda has no built-in "create task" command — tasks are just markdown
-- headings matched by "^#+ (TYPE): (.*)" (see common.getAgendaItems), e.g.:
--   ## TODO: Buy milk #groceries
-- These helpers insert one in that exact shape.
local inboxFile = "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/ai_vault/00-inbox/scratch.md"

---@param append_to string? absolute/~-path to append to; nil = insert below cursor in current buffer
---@param with_schedule boolean? also prompt for a Scheduled date and add it as a task property
local function newTask(append_to, with_schedule)
  vim.ui.input({ prompt = "Task: " }, function(title)
    if not title or title == "" then
      return
    end

    local function finish(date)
      local lines = { "## TODO: " .. title }
      if date and date ~= "" then
        table.insert(lines, string.format("- Scheduled: `%s`", date))
      end

      if append_to then
        local path = vim.fn.expand(append_to)
        local fileLines = vim.fn.readfile(path)
        table.insert(fileLines, "")
        vim.list_extend(fileLines, lines)
        vim.fn.writefile(fileLines, path)
        vim.notify('Captured "' .. title .. '" to ' .. vim.fn.fnamemodify(path, ":~"), vim.log.levels.INFO, { title = "md-agenda" })
      else
        local row = vim.api.nvim_win_get_cursor(0)[1]
        vim.api.nvim_buf_set_lines(0, row, row, false, lines)
        vim.api.nvim_win_set_cursor(0, { row + #lines, 0 })
      end
    end

    if with_schedule then
      local today = os.date("%Y-%m-%d") --[[@as string]]
      vim.ui.input({ prompt = "Scheduled (YYYY-MM-DD, blank = skip): ", default = today }, finish)
    else
      finish(nil)
    end
  end)
end

map("n", "<leader>an", function() newTask(nil, false) end,       { desc = "New task (here)" })
map("n", "<leader>ai", function() newTask(inboxFile, false) end, { desc = "New task (capture to inbox)" })
map("n", "<leader>aN", function() newTask(nil, true) end,        { desc = "New scheduled task (here)" })
map("n", "<leader>aI", function() newTask(inboxFile, true) end,  { desc = "New scheduled task (capture to inbox)" })
