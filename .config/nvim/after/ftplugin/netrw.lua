--[[
  Add filetype icons and change display of vertical bar in netrw windows.
--]]

if not vim.b.did_user_ftplugin then
  local devicons = require("nvim-web-devicons")
  local ns = vim.api.nvim_create_namespace("netrw_devicons")

  vim.api.nvim_create_autocmd({"TextChanged"}, {
    buffer = 0,
    group = vim.api.nvim_create_augroup("NetrwDevicons", {clear = false}),
    callback = function(args)
      -- clear previous icons before re-rendering
      vim.api.nvim_buf_clear_namespace(args.buf, ns, 0, -1)

      for i, line in ipairs(vim.api.nvim_buf_get_lines(args.buf, 0, -1, false)) do
        -- capture tree-view indentation (`|` and spaces) and the entry; skip empty lines and `"` headers
        local prefix, name = line:match('^([|%s]*)([^"].-)$')
        if name then
          -- strip long-listing metadata (after 2+ spaces) and trailing netrw classifiers (*, @, =, |)
          name = name:gsub("%s%s+.*$", ""):gsub("[*@=|]$", "")
          local col = #prefix

          -- read the active netrw syntax highlight group at the start of the filename
          local syn = vim.fn.synIDattr(vim.fn.synID(i, col + 1, 1), "name")
          local icon, hl = devicons.get_icon(name, nil, {default = true})

          -- insert the icon inline before the filename and merge highlight groups
          vim.api.nvim_buf_set_extmark(args.buf, ns, i - 1, col, {
            virt_text = {{(name:sub(-1) == "/" and "" or icon) .. " ", {syn, hl}}},
            virt_text_pos = "inline",
          })
        end
      end
    end
  })

  local winid = vim.api.nvim_get_current_win()
  -- change vertical bar from | to │ by (ab)using concealing
  vim.fn.matchadd("Conceal", [[\(^\([-+|] \)*\)\@<=| \@=]], nil, -1, {conceal = "│"})
  vim.wo[winid][0].winhighlight = "Conceal:netrwTreeBar"
  vim.wo[winid][0].conceallevel = 2
  vim.wo[winid][0].concealcursor = "nvic"
  vim.wo[winid][0].list = false -- in empty directories there is trailing whitespace

  -- make window-local matchadd behave more buffer-locally
  vim.api.nvim_create_autocmd("BufWinLeave", {
    buffer = 0,
    once = true,
    callback = function() vim.fn.clearmatches(winid) end,
  })

  -- wipe buffer on close instead of lingering as an empty hidden buffer
  vim.api.nvim_create_autocmd("BufEnter", {
      buffer = 0,
      once = true,
      callback = function() vim.bo.bufhidden = "wipe" end,
  })

  vim.b.did_user_ftplugin = true
end
