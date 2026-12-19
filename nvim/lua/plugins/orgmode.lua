-- =============================================================================
-- lua/plugins/orgmode.lua
-- orgmode — Org mode clone for Neovim
--
-- Source location (local):
--   ~/.config/nvim/pack/local/opt/orgmode/
--
-- To install (run once in your shell):
--   git clone --depth 1 https://github.com/nvim-orgmode/orgmode \
--     ~/.config/nvim/pack/local/opt/orgmode
--
-- Supersedes md-agenda.nvim (disabled in init.lua) and takes over the
-- <leader>o prefix freed up by disabling obsidian.nvim.
-- =============================================================================

vim.cmd.packadd("orgmode")

require("orgmode").setup({
  org_agenda_files = "~/org/**/*",
  org_default_notes_file = "~/org/todo.org",

  -- Keep the default <leader>o* bindings but also layer on the classic
  -- Emacs Org-mode C-c chords for the most muscle-memory actions.
  -- org_toggle_checkbox is intentionally left alone: real Org overloads
  -- C-c C-c across several context-sensitive actions, which nvim-orgmode
  -- splits into distinct commands that can't all share one chord.
  mappings = {
    org = {
      org_todo = { "cit", "<C-c><C-t>" },
      org_schedule = { "<Leader>ois", "<C-c><C-s>" },
      org_deadline = { "<Leader>oid", "<C-c><C-d>" },
      org_refile = { "<Leader>or", "<C-c><C-w>" },
      org_export = { "<Leader>oe", "<C-c><C-e>" },
      org_insert_link = { "<Leader>oli", "<C-c><C-l>" },
      org_open_at_point = { "<Leader>oo", "<C-c><C-o>" },
      org_priority = { "<Leader>o,", "<C-c>," },
      org_set_tags_command = { "<Leader>ot", "<C-c><C-q>" },
      org_clock_in = { "<Leader>oxi", "<C-c><C-x><C-i>" },
      org_clock_out = { "<Leader>oxo", "<C-c><C-x><C-o>" },
    },
  },
})

-- Experimental LSP support (completion, go-to-definition on links, etc.)
-- No lsp/org.lua needed here — orgmode.nvim ships its own on its runtimepath.
vim.lsp.enable("org")
