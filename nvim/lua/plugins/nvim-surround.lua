-- =============================================================================
-- lua/plugins/nvim-surround.lua
-- nvim-surround — add / change / delete surrounding characters
--
-- To install (run once in your shell):
--   git clone --depth 1 https://github.com/kylechui/nvim-surround \
--     ~/.config/nvim/pack/local/opt/nvim-surround
--
-- Default keymaps (normal mode):
--   ys{motion}{char}  — add surround   e.g. ysiw"  wraps word in "..."
--   cs{old}{new}      — change surround e.g. cs'"  changes '...' → "..."
--   ds{char}          — delete surround e.g. ds(   removes surrounding ()
-- Visual mode:
--   S{char}           — surround selection
-- Insert mode:
--   <C-g>s{char}      — add surround
-- =============================================================================

vim.cmd.packadd("nvim-surround")

require("nvim-surround").setup({
  -- All options below are the defaults — uncomment to override.
  --
  -- As of nvim-surround v4, keymaps are no longer configured via setup() —
  -- the defaults below (ys/yss/yS/ySS/S/gS/ds/cs/cS, <C-g>s/<C-g>S in insert
  -- mode) are applied automatically just by packadd-ing the plugin. To
  -- change them, disable the defaults with vim.g.nvim_surround_no_*_mappings
  -- and bind the <Plug> mappings yourself (see :h nvim-surround.keymaps).

  -- ── Aliases ───────────────────────────────────────────────────────────────
  -- Map a character to a pair. e.g. "q" → `...` for quick backtick wrapping.
  aliases = {
    ["a"] = ">",
    ["b"] = ")",
    ["B"] = "}",
    ["r"] = "]",
    ["q"] = { '"', "'", "`" },  -- q cycles through quote types
    ["s"] = { "}", "]", ")", ">", '"', "'", "`" },
  },

  -- ── Highlight ─────────────────────────────────────────────────────────────
  -- Briefly highlight the surrounding pair after an operation.
  highlight = { duration = 0 },

  -- ── Move cursor ───────────────────────────────────────────────────────────
  -- Where to place the cursor after `ys` / `cs`.
  move_cursor = "begin",
})
