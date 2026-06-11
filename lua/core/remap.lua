-- Set space as the leader key
vim.g.mapleader = " "

-- Toggle the NvimTree file explorer
vim.keymap.set("n", "<leader>pv", vim.cmd.NvimTreeToggle)

-- Move selected lines down/up in visual mode (and re-indent)
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Join lines but keep cursor in place (instead of jumping to end)
vim.keymap.set("n", "J", "mzJ`z")

-- Half-page jump down/up but keep cursor centered on screen
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- Go to next/prev search result but keep cursor centered on screen
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Restart LSP server (when it's acting up)
vim.keymap.set("n", "<leader>zig", "<cmd>LspRestart<cr>")

-- Paste over selection without losing what's in your yank register
vim.keymap.set("x", "<leader>p", [["_dP]])

-- Yank to system clipboard (works in normal and visual mode)
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
-- Yank rest of line to system clipboard
vim.keymap.set("n", "<leader>Y", [["+Y]])

-- Delete to black hole register (delete without clobbering your yank)
vim.keymap.set({ "n", "v" }, "<leader>d", "\"_d")

-- Make Ctrl-C behave exactly like Escape in insert mode
vim.keymap.set("i", "<C-c>", "<Esc>")

-- Disable Ex mode (Q is easy to hit by accident and nobody wants it)
vim.keymap.set("n", "Q", "<nop>")

-- Format current file using LSP.
-- Filter out eslint so it doesn't fight the real formatter (astro/prettier, ts_ls, etc.)
-- over the same buffer, which corrupts Astro templates.
vim.keymap.set("n", "<leader>f", function()
  vim.lsp.buf.format({
    filter = function(client)
      return client.name ~= "eslint"
    end,
  })
end)

-- Navigate quickfix list (next/prev) and center cursor
vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz")

-- Navigate location list (next/prev) and center cursor
vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")
