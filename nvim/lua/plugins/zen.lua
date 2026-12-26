local restore_motions

local function screen_row_motions(buf, win)
  local existing = {}
  for _, map in ipairs(vim.api.nvim_buf_get_keymap(buf, "n")) do
    existing[map.lhs] = true
  end

  local installed = {}
  for _, key in ipairs { "j", "k" } do
    if not existing[key] then
      vim.keymap.set("n", key, function()
        if vim.api.nvim_get_current_win() == win and vim.v.count == 0 then
          return "g" .. key
        end
        return key
      end, { buffer = buf, expr = true, desc = "Move by screen row in Markdown Zen Mode" })
      installed[#installed + 1] = key
    end
  end

  return function()
    if vim.api.nvim_buf_is_valid(buf) then
      for _, key in ipairs(installed) do
        vim.keymap.del("n", key, { buffer = buf })
      end
    end
  end
end

return {
  "folke/zen-mode.nvim",
  cmd = "ZenMode",
  opts = {
    window = {
      width = 80,
      options = {
        number = false,
        relativenumber = false,
        signcolumn = "no",
        foldcolumn = "0",
      },
    },
    on_open = function(win)
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].filetype ~= "markdown" then
        return
      end

      vim.treesitter.start(buf, "markdown")
      local wo = vim.wo[win]
      wo.wrap = true
      wo.linebreak = true
      wo.conceallevel = 2
      wo.concealcursor = ""
      restore_motions = screen_row_motions(buf, win)
    end,
    on_close = function()
      if restore_motions then
        restore_motions()
        restore_motions = nil
      end
    end,
  },
}
