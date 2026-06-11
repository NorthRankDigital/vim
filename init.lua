-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load core settings and remaps before plugins
require("core")

-- Setup lazy.nvim (minimal, no extra UI noise)
require("lazy").setup("plugins", {
  change_detection = { notify = false },
  checker = { enabled = false },
})

-- Make TODO/FIXME comments stand out (treesitter highlights these via @comment.todo)
vim.api.nvim_set_hl(0, 'Todo', { fg = '#00FFFF', bg = 'NONE', bold = true })
