local term = require "kraxli.term"

describe("term", function()
  it("direction -> snacks position", function()
    eq("right", term._snacks_opts({ direction = "vertical", size = 80 }).win.position)
    eq(80, term._snacks_opts({ direction = "vertical", size = 80 }).win.width)
    eq("bottom", term._snacks_opts({ direction = "horizontal", size = 20 }).win.position)
    eq(20, term._snacks_opts({ direction = "horizontal", size = 20 }).win.height)
    eq("float", term._snacks_opts({ direction = "float" }).win.position)
    eq(7, term._snacks_opts({ count = 7 }).count)
  end)
  it("send writes to the terminal channel with a trailing CR", function()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.b[buf].snacks_terminal = { id = 99 }
    _G.Snacks = { terminal = { list = function() return { { buf = buf } } end } }
    local sent
    stub(vim.api, "nvim_chan_send", function(ch, text) sent = { ch, text } end)
    eq(true, term.send("print(1)", 99))
    eq("print(1)\r", sent[2])
    eq(vim.bo[buf].channel, sent[1])
    stub(vim, "notify", function() end)
    eq(false, term.send("x", 5))
    _G.Snacks = nil
  end)
end)
