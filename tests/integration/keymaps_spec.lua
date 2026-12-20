T.boot()

local function m(lhs, mode, buf)
  local d = vim.fn.maparg(lhs, mode or "n", false, true)
  if buf ~= nil and d.buffer ~= 1 then return {} end
  return d
end
local function desc(lhs, mode) return m(lhs, mode).desc end
local function has_desc(lhs, pat, mode)
  local d = desc(lhs, mode)
  ok(d and d:match(pat), ("%s (%s): desc %s does not match %s"):format(lhs, mode or "n", vim.inspect(d), pat))
end
local function unmapped(lhs, mode)
  eq(true, vim.tbl_isempty(m(lhs, mode)), lhs .. " (" .. (mode or "n") .. ") should be unmapped: " .. vim.inspect(m(lhs, mode)))
end

describe("global keymaps", function()
  it("core overrides", function()
    unmapped("<C-s>", "i") -- native signature help
    unmapped("<C-s>", "n")
    has_desc("<leader>qq", "Quit All") -- LazyVim core, kept (user decision)
    eq("<cmd>lazy<cr>", m("<leader>pl").rhs:lower())
    eq("<cmd>enew<cr>", m("<leader>n").rhs:lower())
    has_desc("<leader>Q", "Quit all")
    has_desc("<leader>cs", "Toggle Outline") -- quarto-aware toggle (lua/plugins/outline.lua)
    has_desc("<leader>lS", "Symbols outline") -- same, AstroNvim key
    has_desc("<leader>uf", "%(Buffer%)")
    ok(not desc("<leader>uF"):match "%(Buffer%)", desc "<leader>uF")
    eq("<c-\\><c-n>", m("<Esc>", "t").rhs:lower())
    eq("<c-\\><c-n>", m("jj", "t").rhs:lower())
    eq("<Esc>", m("jj", "i").rhs)
    eq("q", m("Q").rhs)
  end)
  it("surround / flash", function()
    unmapped("s")
    unmapped("S")
    has_desc("sa", "Add Surrounding")
    has_desc("sd", "Delete Surrounding")
    has_desc("sr", "Replace Surrounding")
    has_desc("gs", "^Flash$")
    has_desc("gS", "Flash Treesitter")
  end)
  it("prefix table owners", function()
    has_desc("<leader>aa", "Antigravity")
    has_desc("<leader>a<CR>", "Toggle AI CLI")
    has_desc("<C-.>", "Toggle AI CLI")
    -- codecompanion mirrors sidekick's <leader>a… on <leader>C…
    for _, mode in ipairs { "n", "i", "x", "t" } do has_desc("<C-,>", "Toggle AI chat", mode) end
    has_desc("<leader>C<CR>", "Toggle AI chat")
    has_desc("<leader>Cs", "adapter")
    has_desc("<leader>Cf", "Add File")
    has_desc("<leader>Cd", "Close AI chat")
    for _, mode in ipairs { "n", "x" } do
      has_desc("<leader>Ct", "AI chat", mode)
      has_desc("<leader>Cp", "action palette", mode)
      has_desc("<leader>Ci", "inline edit", mode)
    end
    has_desc("<leader>Cv", "Add Selection", "x")
    has_desc("<M-BS>", "Toggle Oil")
    has_desc("<leader>O", "Toggle Oil")
    has_desc("<BS>", "previous position")
    has_desc("<S-BS>", "next position")
    has_desc("<M-BS>", "Delete previous word", "i")
    has_desc("<leader>ae", "Apply NES")
    has_desc("<leader>br", "Move buffer left")
    has_desc("<leader>bR", "Close buffers to the right")
    has_desc("<leader>bs", "Scratch")
    has_desc("<leader>ft", "Terminals")
    has_desc("<leader>fn", "Notification History")
    has_desc("<leader>tf", "Terminal float")
    has_desc("<leader>tp", "Iron")
    unmapped("<leader>tt") -- neotest moved
    has_desc("<leader>Tt", "Run test")
    has_desc("<leader>Td", "Debug test")
    unmapped("<leader>td")
    has_desc("<leader>m<CR>", "Overseer")
    unmapped("<leader>ow")
    has_desc("<leader>Rs", "Select Refactor")
    unmapped("<leader>rs")
    has_desc("<leader>rP", "python REPL")
    has_desc("<leader>Ss", "Restore Session")
    unmapped("<leader>qs")
    has_desc("<leader>E", "Toggle Explorer Focus")
    has_desc("<leader>xq", "Toggle quickfix")
    has_desc("<leader>A<CR>", "Current")
    has_desc("<leader>sx", "Replace current word")
    has_desc("<leader>D<CR>", "CodeDiff")
    has_desc("<leader>Du", "DBUI")
    has_desc("<leader>gG", "Lazygit %(cwd%)")
    has_desc("<leader>gg", "Lazygit %(Root Dir%)")
    has_desc("<leader>gN", "Neogit")
    has_desc("<S-Tab>", "Neogit")
    has_desc("<leader>gi", "GitHub Issues")
    unmapped("<leader>Gpo") -- util.gh (gh.nvim) removed
    has_desc("<leader>vv", "virtual environment")
    has_desc("<leader>P", "Paste image")
    has_desc("<leader>zt", "Toggle checkbox")
    has_desc("<leader>zz", "Panel")
    has_desc("<C-h>", "left window")
    has_desc("<C-Up>", "Resize split up")
    has_desc("z=", "Spell")
    has_desc("<C-PageDown>", "Next buffer")
    has_desc("ga", "Easy Align")
    has_desc("<F8>", "Breakpoint")
    has_desc("<leader>u(", "rainbow")
    has_desc("<leader>fw", "Find words %(Root Dir%)")
    has_desc("<leader>fW", "Find words %(cwd%)")
    has_desc("<leader>fc", "Find commands")
    has_desc("<leader>fC", "Find config file")
    has_desc("<leader>fk", "Find keymaps")
  end)
  it("<C-c> on the command line copies it (setreg stubbed)", function()
    local regs, orig, orig_get = {}, vim.fn.setreg, vim.fn.getcmdline
    vim.fn.setreg = function(r, v) regs[r] = v return 0 end
    vim.fn.getcmdline = function() return "edit foo.txt" end
    vim.fn.maparg("<C-c>", "c", false, true).callback()
    vim.fn.setreg, vim.fn.getcmdline = orig, orig_get
    eq("edit foo.txt", regs['"'])
    eq("edit foo.txt", regs["+"])
  end)
  it("q: is not mapped, so q (close buffer) doesn't wait", function()
    eq("", vim.fn.maparg("q:", "n"))
    eq("q:", vim.fn.maparg("c:", "n")) -- command-line window stays on c:
  end)
  it("no global normal map is a strict prefix of another (timeout clashes)", function()
    local maps = {}
    for _, k in ipairs(vim.api.nvim_get_keymap "n") do
      maps[vim.keycode(k.lhs)] = k
    end
    local intended = { [vim.keycode "gc"] = true } -- gc: comment operator vs gcc/gco/gcO
    local clashes = {}
    for lhs, k in pairs(maps) do
      local real = (k.rhs and k.rhs ~= "") or k.callback
      local group = k.desc and k.desc:match "^%+"
      if real and not group and not intended[lhs] and not lhs:match "^<Plug>" and not k.lhs:match "<Plug>" then
        for other in pairs(maps) do
          if other ~= lhs and other:sub(1, #lhs) == lhs then
            table.insert(clashes, vim.fn.keytrans(lhs) .. " < " .. vim.fn.keytrans(other) .. " [" .. tostring(k.desc) .. "]")
          end
        end
      end
    end
    table.sort(clashes)
    eq({}, clashes)
  end)
end)

describe("buffer-local keymaps", function()
  it("quickfix: - / | open entries in splits (old bqf keys)", function()
    vim.fn.setqflist({ { filename = vim.fn.tempname(), lnum = 1, text = "x" } })
    vim.cmd "copen"
    has_desc("-", "Open in split")
    has_desc("|", "Open in vsplit")
    vim.cmd "cclose"
  end)
  it("python: iron", function()
    local buf = T.file("a.py", { "x = 1" })
    has_desc("<leader>rl", "Send line")
    eq(1, m("<leader>rl").buffer)
    eq(true, vim.tbl_isempty(m("<leader>qp", "n", buf)), "no quarto keys in python")
  end)
  it("quarto: quarto runner + quarto prefix", function()
    T.file("a.qmd", { "```{python}", "1", "```" })
    eq("quarto", vim.bo.filetype)
    has_desc("<leader>rl", "Quarto run line")
    has_desc("<leader>qp", "Quarto preview")
  end)
  it("markdown: quarto prefix, preview, header keys", function()
    T.file("a.md", { "# t" })
    has_desc("<leader>qp", "Quarto preview")
    has_desc("<leader>V", "Preview")
    has_desc("<leader>zh", "Header promote")
  end)
  it("org: default keymaps, global <leader>oo kept, no buffer-local prefix clashes", function()
    local buf = T.file("a.org", { "* TODO test", "- item" })
    vim.wait(1000, function() return vim.fn.maparg("<leader>os", "n", false, true).buffer == 1 end)
    has_desc("<leader>ot", "Set tags")
    has_desc("cit", "Next TODO")
    -- user request: <leader>ob = next TODO state, babel moved to <leader>oB…
    has_desc("<leader>ob", "Next TODO")
    has_desc("<leader>oBe", "Execute src block")
    has_desc("<leader>oBt", "Tangle")
    eq(true, vim.tbl_isempty(m("<leader>obe", "n", buf)))
    has_desc("<CR>", "Open link")
    has_desc("<leader>oo", "gtd%-actions") -- global, not shadowed
    eq(true, vim.tbl_isempty(m("<leader>oO", "n", buf)))
    -- buffer-local maps that are a strict prefix of another buffer-local or global map
    local all = {}
    for _, k in ipairs(vim.api.nvim_get_keymap "n") do all[vim.keycode(k.lhs)] = k end
    for _, k in ipairs(vim.api.nvim_buf_get_keymap(buf, "n")) do all[vim.keycode(k.lhs)] = k end
    local clashes = {}
    for _, k in ipairs(vim.api.nvim_buf_get_keymap(buf, "n")) do
      local lhs = vim.keycode(k.lhs)
      local real = ((k.rhs and k.rhs ~= "") or k.callback) and not (k.desc or ""):match "^%+"
      if real and #lhs > 1 then
        for other in pairs(all) do
          if other ~= lhs and other:sub(1, #lhs) == lhs then table.insert(clashes, vim.fn.keytrans(lhs) .. " < " .. vim.fn.keytrans(other)) end
        end
      end
    end
    table.sort(clashes)
    eq({}, clashes)
  end)
  it("org: <leader>oC toggles the column view (overlay and table)", function()
    local buf = T.file("cols.org", { "* TODO one", ":PROPERTIES:", ":Effort: 1:00", ":END:", "* DONE two" })
    vim.wait(1000, function() return vim.fn.maparg("<leader>os", "n", false, true).buffer == 1 end)
    has_desc("<leader>oC", "Toggle column view")
    local function overlay_open()
      for _, k in ipairs(vim.api.nvim_buf_get_keymap(buf, "n")) do
        if (k.desc or ""):find "^org columns:" then return true end
      end
      return false
    end
    local toggle = vim.fn.maparg("<leader>oC", "n", false, true).callback
    toggle()
    vim.wait(500, overlay_open)
    eq(true, overlay_open())
    toggle()
    eq(false, overlay_open())
    -- table view (columns_view = "table"): a split with an orgcolumns buffer, closed by the toggle
    require("org.columns").open { view = "table" }
    local function table_open()
      for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "orgcolumns" then return true end
      end
      return false
    end
    eq(true, table_open())
    vim.api.nvim_set_current_win(vim.fn.bufwinid(buf))
    toggle()
    eq(false, table_open())
  end)
  it("R: R.nvim keys, no shadowing bare keys, no insert <Space> maps", function()
    if vim.fn.executable "R" ~= 1 then skip "R not installed" end
    local buf = T.file("a.R", { "x <- 1" })
    eq("r", vim.bo.filetype)
    vim.wait(500)
    eq("<Plug>RSendLine", m("<leader>rl", "n", buf).rhs)
    for _, lhs in ipairs { "fa", "fc", "fd", "pp", "pd", "aa", "ao", "m", "r<Left>" } do
      eq(true, vim.tbl_isempty(m(lhs, "n", buf)), lhs .. " must not be mapped in R buffers")
    end
    for _, k in ipairs(vim.api.nvim_buf_get_keymap(buf, "i")) do
      ok(not vim.keycode(k.lhs):match "^ " and not k.lhs:match "^r<", "insert map " .. k.lhs)
    end
  end)
end)
