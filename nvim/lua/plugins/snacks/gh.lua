-- =============================================================================
-- lua/plugins/snacks/gh.lua
-- GitHub CLI integration — view PRs, review comments, Actions runs.
-- Requires:  gh  CLI on your $PATH and authenticated (`gh auth login`).
-- Install gh: https://cli.github.com
-- =============================================================================

-- ── Keymaps ───────────────────────────────────────────────────────────────────
-- <leader>gy/gY not gp/gP: gitsigns.lua's buffer-local <leader>gp/<leader>gP
-- (hunk preview) would otherwise shadow these globals in every git-tracked buffer.
vim.keymap.set("n", "<leader>gy",  function() Snacks.picker.git_log_line() end, { desc = "GitHub: log line" })
vim.keymap.set("n", "<leader>gY",  function() Snacks.gh.pr() end,               { desc = "GitHub: pull requests" })

return {
  enabled = true,
}
