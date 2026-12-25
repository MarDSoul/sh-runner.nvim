local M = {}

local config = {
  filetypes = { 'norg', 'markdown' },
  keymap = '<leader>rs',
  prefix = 'run_',
}

local parsers = {
  norg = {
    parent = 'ranged_verbatim_tag',
    runner = 'tag_parameters',
    content = 'ranged_verbatim_tag_content'
  },
  markdown = {
    parent = 'fenced_code_block',
    runner = 'info_string',
    content = 'code_fence_content'
  }
}

local function find_parent_by_type(node, parser)
  if not node then
    return nil
  end

  if node:type() == parser.parent then
    return node
  end

  return find_parent_by_type(node:parent(), parser)
end

local function get_node_data(parent_node, parser)
  local runner, content

  local children = parent_node:named_children()
  for i, child in ipairs(children) do
    local type = child:type()
    if type == parser.runner then
      runner = vim.treesitter.get_node_text(child, 0)
    elseif type == parser.content then
      content = vim.treesitter.get_node_text(child, 0)
    end
  end

  return runner, content
end

local function get_runner_name(runner)
  local runner_name
  local parts = vim.split(vim.trim(runner), '%s+')
  runner_name = config.prefix .. table.concat(parts, '_') .. '.sh'
  return runner_name
end

M.run_sh = function()
  local current_node = vim.treesitter.get_node()
  local parser = parsers[vim.bo.filetype]
  local node = find_parent_by_type(current_node, parser)

  if not node then
    print('Nothing...')
    return
  end

  local runner, content = get_node_data(node, parser)

  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_open_tabpage(buf, true, {after = -1})

  local tmp_file = vim.fn.tempname()
  vim.fn.writefile(vim.split(content, '\n'), tmp_file)
  local script = get_runner_name(runner)
  vim.fn.termopen(script .. ' ' .. tmp_file, { detach = true })
end

M.setup = function(opts)
  config = vim.tbl_deep_extend("force", config, opts or {})

  vim.api.nvim_create_autocmd("FileType", {
    pattern = config.filetypes,
    callback = function()
      vim.keymap.set(
        'n',
        config.keymap,
        function() M.run_sh() end,
        { buffer = true, desc = "Run code block" }
      )
    end,
  })
end

return M
