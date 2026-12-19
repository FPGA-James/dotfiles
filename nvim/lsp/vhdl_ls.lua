-- =============================================================================
-- lsp/vhdl_ls.lua — VHDL (rust_hdl)
-- Root file: vhdl_ls.toml  ← REQUIRED, must be created at project root.
--
-- Minimal vhdl_ls.toml:
--   [libraries]
--   work.files = ['src/**/*.vhd']
--   tb.files   = ['tb/**/*.vhd']
--
-- Install: cargo install vhdl_ls
--   OR download from https://github.com/VHDL-LS/rust_hdl/releases
--
-- `cargo install` only builds the binary — it does NOT include the bundled
-- `vhdl_libraries` standard-library sources (ieee/std/etc.) that ship
-- alongside it in the GitHub release zip. Without them, vhdl_ls panics on
-- startup ("Couldn't find installed libraries...") and never attaches, so
-- no diagnostics are ever published. scripts/install.sh sparse-clones just
-- that folder to ~/.local/share/rust_hdl/vhdl_libraries; -l below points
-- vhdl_ls at it explicitly (see `vhdl_ls --help`).
-- =============================================================================
return {
  cmd        = { "vhdl_ls", "-l", vim.fn.expand("~/.local/share/rust_hdl/vhdl_libraries") },
  filetypes  = { "vhdl" },
  root_markers = {
    "vhdl_ls.toml",   -- required for meaningful analysis
    ".git",
  },
}
