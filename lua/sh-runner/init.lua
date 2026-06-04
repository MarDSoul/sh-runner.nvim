local M = {}

local config = {
  filetypes = { 'norg' },
  keymap = '<leader>rs',
  prefix = 'run_',
}

local function find_parent_by_type(node)
  if not node then
    return nil
  end

  if node:type() == 'ranged_verbatim_tag' then
    return node
  end

  return find_parent_by_type(node:parent())
end

local function get_node_data(parent_node)
  local runner, content

  local children = parent_node:named_children()
  for i, child in ipairs(children) do
    local type = child:type()
    if type == 'tag_parameters' then
      runner = vim.treesitter.get_node_text(child, 0)
    elseif type == 'ranged_verbatim_tag_content' then
      content = vim.treesitter.get_node_text(child, 0)
    end
  end

  return runner, content
end

M.run_sh = function()
  local current_node = vim.treesitter.get_node()
  local node = find_parent_by_type(current_node)

  if not node then
    print('Nothing...')
    return
  end

  local runner, content = get_node_data(node)

  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_open_tabpage(buf, true, {after = -1})

  local tmp_file = vim.fn.tempname()
  vim.fn.writefile(vim.split(content, '\n'), tmp_file)
  local script = config.prefix .. runner .. '.sh'
  -- couldn't win in the battle with new API jobstart()
  vim.fn.termopen(script .. ' ' .. tmp_file, { detach = true })
end

M.setup = function(opts)
  config = vim.tbl_deep_extend("force", config, opts or {})

  vim.api.nvim_create_autocmd("FileType", {
    pattern = config.filetypes,
    callback = function()
      vim.keymap.set('n', config.keymap, function() M.run_sh() end, { buffer = true, desc = "Run code block" })
    end,
  })
end

return M
