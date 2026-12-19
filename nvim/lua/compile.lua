-- =============================================================================
-- lua/compile.lua
-- HDL "compile buffer" keybindings — mirrors Emacs vhdl-mode's C-c C-c
-- (vhdl-compile), which runs the configured compiler against the current
-- file for fast syntax/semantic feedback, quickfix-jumpable.
--
-- <leader>cc — single-file check via the filetype's compiler:
--                ghdl -a --std=08     for vhdl
--                iverilog -t null             for verilog
--                verilator --lint-only -sv    for systemverilog
--              Fast, but — same limitation as vhdl-mode's C-c C-c — won't
--              resolve cross-file dependencies unless already analyzed into
--              the work library. Always the current buffer's file only —
--              use <leader>cm for real multi-file builds.
-- <leader>cl — lint the current file only:
--                vsg -f <file> -of syntastic   for vhdl (from the project's
--                                               .venv if one exists, else $PATH)
--                verible-verilog-lint <file>   for verilog / systemverilog
-- <leader>cm — run `make` from the nearest Makefile above the current file,
--              for projects that already have a full build/sim flow.
-- <leader>cL — run `make lint` the same way — matches the lint-vhdl/lint-sv
--              targets (vsg + verilator) already in most of these Makefiles.
-- <leader>cs — run `make sim` the same way — matches the sim target
--              (FRAMEWORK=vunit|cocotb SIM=ghdl|verilator|icarus) in most
--              of these Makefiles.
-- <leader>cd — run `make doc-html` the same way — matches the doc-html
--              target from hdl-autodoc (github.com/FPGA-James/HDLAutoDoc),
--              for projects that vendor it as third_party/hdl_autodoc/.
--
-- Requires ghdl, iverilog, verilator, and verible-verilog-lint on $PATH
-- (ghdl/iverilog ship with oss-cad-suite; vsg is looked up per-project, see
-- find_vsg below).
-- Buffer-local: only attaches in vhdl / verilog / systemverilog buffers.
-- =============================================================================

-- Runs cmd async in cwd, feeds output through efm into the quickfix list.
-- efm = nil uses the global 'errorformat' (useful for `make`, whose output
-- format depends on whatever the Makefile actually invokes).
local function run_async(cmd, cwd, efm)
  -- vim.system() throws synchronously (not via the callback) when cmd[1]
  -- can't be resolved on $PATH, e.g. a tool that isn't installed.
  local ok, handle_or_err = pcall(vim.system, cmd, { cwd = cwd, text = true }, function(result)
    vim.schedule(function()
      local output = (result.stdout or "") .. (result.stderr or "")
      local lines = vim.split(output, "\n", { trimempty = true })
      local what = { title = table.concat(cmd, " "), lines = lines }
      if efm then
        what.efm = efm
      end
      vim.fn.setqflist({}, " ", what)

      if result.code == 0 then
        vim.notify(table.concat(cmd, " ") .. " — OK", vim.log.levels.INFO)
        vim.cmd("cclose")
      else
        vim.notify(table.concat(cmd, " ") .. " — failed (exit " .. result.code .. ")", vim.log.levels.ERROR)
        vim.cmd("copen")
      end
    end)
  end)

  if not ok then
    vim.notify("Command not found: " .. cmd[1] .. " (" .. table.concat(cmd, " ") .. ")", vim.log.levels.ERROR)
  end
end

-- Finds the nearest Makefile above `dir`, running `make [target]` there.
-- target = nil runs the default target. Warns instead of erroring when no
-- Makefile exists.
local function run_make(dir, target)
  local makefile = vim.fn.findfile("Makefile", dir .. ";")
  if makefile == "" then
    vim.notify("No Makefile found above " .. dir, vim.log.levels.WARN)
    return
  end
  vim.cmd("silent! wall")
  local cmd = target and { "make", target } or { "make" }
  run_async(cmd, vim.fn.fnamemodify(makefile, ":h"), nil)
end

-- vsg lives in each project's .venv (see e.g. ~/Workspace/uart/Makefile's
-- check-venv), not on global $PATH. Fall back to plain "vsg" so this still
-- works if it's ever installed globally or the venv is already active.
local function find_vsg(dir)
  local venv = vim.fn.finddir(".venv", dir .. ";")
  if venv == "" then
    return "vsg"
  end
  -- finddir() returns a path relative to Neovim's global cwd when the match
  -- sits at or below it — but run_async spawns the subprocess with cwd set
  -- to the *file's* directory, a different base, so a relative result here
  -- silently breaks (ENOENT) unless the two happen to coincide. Canonicalize.
  local candidate = vim.fn.fnamemodify(venv, ":p") .. "bin/vsg"
  if vim.fn.executable(candidate) == 1 then
    return candidate
  end
  return "vsg"
end

local compilers = {
  vhdl = {
    efm = "%f:%l:%c:error: %m,%f:%l:%c:warning: %m",
    cmd = function(file) return { "ghdl", "-a", "--std=08", file } end,
    lint_efm = "ERROR: %f(%l)%m,WARNING: %f(%l)%m",
    lint_cmd = function(file)
      return { find_vsg(vim.fn.fnamemodify(file, ":h")), "-f", file, "-of", "syntastic" }
    end,
  },
  verilog = {
    efm = "%f:%l: error: %m,%f:%l: warning: %m,%f:%l: %m",
    cmd = function(file) return { "iverilog", "-t", "null", file } end,
    lint_efm = "%f:%l:%c-%*\\d: %m",
    lint_cmd = function(file) return { "verible-verilog-lint", file } end,
  },
  systemverilog = {
    efm = "%%Error%*[^:]: %f:%l:%c: %m,%%Warning%*[^:]: %f:%l:%c: %m",
    cmd = function(file) return { "verilator", "--lint-only", "-sv", file } end,
    lint_efm = "%f:%l:%c-%*\\d: %m",
    lint_cmd = function(file) return { "verible-verilog-lint", file } end,
  },
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = vim.tbl_keys(compilers),
  callback = function(args)
    local spec = compilers[vim.bo[args.buf].filetype]

    vim.keymap.set("n", "<leader>cc", function()
      vim.cmd("silent! write")
      local file = vim.api.nvim_buf_get_name(args.buf)
      run_async(spec.cmd(file), vim.fn.fnamemodify(file, ":h"), spec.efm)
    end, { buffer = args.buf, desc = "Compile buffer (single-file check)" })

    vim.keymap.set("n", "<leader>cl", function()
      vim.cmd("silent! write")
      local file = vim.api.nvim_buf_get_name(args.buf)
      run_async(spec.lint_cmd(file), vim.fn.fnamemodify(file, ":h"), spec.lint_efm)
    end, { buffer = args.buf, desc = "Lint buffer (single-file)" })

    vim.keymap.set("n", "<leader>cm", function()
      run_make(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":h"), nil)
    end, { buffer = args.buf, desc = "Run make (project root)" })

    vim.keymap.set("n", "<leader>cL", function()
      run_make(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":h"), "lint")
    end, { buffer = args.buf, desc = "Run make lint (project root)" })

    vim.keymap.set("n", "<leader>cs", function()
      run_make(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":h"), "sim")
    end, { buffer = args.buf, desc = "Run make sim (project root)" })

    vim.keymap.set("n", "<leader>cd", function()
      run_make(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":h"), "doc-html")
    end, { buffer = args.buf, desc = "Run make doc-html (hdl-autodoc)" })
  end,
})
