--[[
  Open directories in fzf by default.
--]]

if not vim.b.did_user_ftplugin then
  local buf = vim.api.nvim_get_current_buf()
  local dir = vim.api.nvim_buf_get_name(buf)

  pcall(vim.api.nvim_del_augroup_by_name, "nvim.dir")

  vim.schedule(function()
    vim.api.nvim_buf_delete(buf, {force = true})
    require("fzf-lua").files{cwd = dir}
  end)

  vim.b.did_user_ftplugin = true
end
