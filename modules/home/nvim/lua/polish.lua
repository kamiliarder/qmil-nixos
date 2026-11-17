-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here
--

-- make clipboard copy to wl-clipboard

vim.g.clipboard = {
  name = "wl-clipboard",
  copy = {
    ["+"] = "wl-copy",
    ["*"] = "wl-copy",
  },
  paste = {
    ["+"] = "wl-paste --no-newline",
    ["*"] = "wl-paste --no-newline",
  },
  cache_enabled = 0,
}

-- cpp code runner help
vim.api.nvim_create_autocmd("FileType", {
  pattern = "cpp",
  callback = function(args)
    vim.keymap.set("n", "<F5>", function()
      vim.cmd "write"
      local src = vim.fn.shellescape(vim.fn.expand "%:p")
      local out = vim.fn.shellescape(vim.fn.tempname())
      vim.cmd(
        "botright 12split | terminal g++ -std=c++20 -Wall -Wextra -g "
          .. src .. " -o " .. out .. " && " .. out
      )
      vim.cmd "startinsert"
    end, { buffer = args.buf, desc = "Compile & run C++" })
    vim.opt_local.makeprg = "g++ -std=c++20 -Wall -Wextra -g % -o %:r"
vim.keymap.set("n", "<F6>", "<cmd>write | make | copen<cr>", { buffer = args.buf, desc = "Compile (quickfix)" })
  end,
})
