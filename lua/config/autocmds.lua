-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- 禁用 LazyVim 默认的拼写检查（针对 Markdown 等文本文件）
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.schedule(function()
      -- 删除 LazyVim 的拼写检查自动命令组
      pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_wrap_spell")
    end)
  end,
  once = true,
})

-- 确保 Markdown 文件不启用拼写检查
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.spell = false
  end,
})

-- SSH 下复制时，经 OSC 52 把内容同步到本地终端的剪贴板
-- 只接管复制方向；粘贴本地内容请用终端自身的粘贴（Ctrl+Shift+V），避免读剪贴板时等待终端响应
if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
  vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("ssh_osc52_yank", { clear = true }),
    callback = function()
      local lines = vim.deepcopy(vim.v.event.regcontents)
      if vim.v.event.regtype == "V" then
        table.insert(lines, "") -- 整行复制时补上末尾换行
      end
      require("vim.ui.clipboard.osc52").copy("+")(lines)
    end,
  })
end
