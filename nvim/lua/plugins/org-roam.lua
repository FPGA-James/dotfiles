-- =============================================================================
-- lua/plugins/org-roam.lua
-- org-roam.nvim — port of org-roam for Neovim, built on orgmode
--
-- Source location (local):
--   ~/.config/nvim/pack/local/opt/org-roam.nvim/
--
-- To install (run once in your shell):
--   git clone --depth 1 https://github.com/chipsenkbeil/org-roam.nvim \
--     ~/.config/nvim/pack/local/opt/org-roam.nvim
--
-- Depends on nvim-orgmode/orgmode 0.7.0+ — packadd/setup order in init.lua
-- requires plugins.orgmode to run before plugins.org-roam.
--
-- Prefix is <leader>r ("roam") rather than the plugin's default <leader>n,
-- since <leader>n is already the "notifications" which-key group here.
-- =============================================================================

vim.cmd.packadd("org-roam.nvim")

require("org-roam").setup({
  directory = "~/org/roam",

  bindings = {
    prefix = "<Leader>r",
  },

  extensions = {
    dailies = {
      -- Reuses the existing ~/org/roam/daily/ folder.
      directory = "daily",
    },
  },

  -- Template keys must be exactly one character. "d" is the plugin's own
  -- blank default, kept for quick untyped captures; folders below are
  -- pre-created (see people/meetings/projects under ~/org/roam) since
  -- capture targets aren't guaranteed to mkdir -p on their own.
  templates = {
    d = {
      description = "default",
      template = "%?",
      target = "%<%Y%m%d%H%M%S>-%[slug].org",
    },
    p = {
      description = "person",
      template = "#+FILETAGS: :person:\n\n* %[title]\n- Role ::\n- Email ::\n\n** Notes\n%?",
      target = "people%[sep]%[slug].org",
    },
    m = {
      description = "meeting",
      template = "#+FILETAGS: :meeting:\n\n* %[title]\n:PROPERTIES:\n:DATE: %U\n:END:\n\n** Attendees\n- \n\n** Agenda\n- %?\n\n** Notes\n\n** Action items\n- [ ] ",
      target = "meetings%[sep]%<%Y%m%d%H%M%S>-%[slug].org",
    },
    j = {
      description = "project",
      template = "#+FILETAGS: :project:\n\n* %[title]\n:PROPERTIES:\n:STATUS: active\n:END:\n\n** Overview\n%?\n\n** Tasks\n\n** Notes\n",
      target = "projects%[sep]%[slug].org",
    },
  },
})

-- ── Classic Emacs org-roam chords (C-c n ...) ────────────────────────────────
-- org-roam.nvim's own `bindings` table only accepts one lhs per action, so
-- the leader-based bindings above and these chords are wired separately,
-- both calling straight into the same API — same pattern as the C-c chords
-- layered onto orgmode's own <leader>o* mappings in plugins/orgmode.lua.
local org_roam = require("org-roam")
local map = vim.keymap.set
map("n", "<C-c>nl", function() org_roam.ui.toggle_node_buffer() end, { desc = "Org-roam: toggle buffer" })
map("n", "<C-c>nf", function() org_roam.api.find_node() end, { desc = "Org-roam: find node" })
map("n", "<C-c>ni", function() org_roam.api.insert_node() end, { desc = "Org-roam: insert node" })
map("n", "<C-c>nc", function() org_roam.api.capture_node() end, { desc = "Org-roam: capture node" })
