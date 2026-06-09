local M = {}

local function current_case()
  local row = vim.api.nvim_win_get_cursor(0)[1]

  for i = row, 1, -1 do
    local line = vim.fn.getline(i)

    local name = line:match('^%s*TEST_CASE.-"([^"]+)"')
    if name then
      return name
    end
  end

  return nil
end

local function current_section()
  local row = vim.api.nvim_win_get_cursor(0)[1]

  for i = row, 1, -1 do
    local line = vim.fn.getline(i)

    local name = line:match('^%s*SECTION.-"([^"]+)"')
    if name then
      return name
    end
  end

  return nil
end

function M.run_scenario()
  local case = current_case()
  local section = current_section()
  vim.system(
    {
      "cmake",
      "--build",
      "./build/"
    },
    { text = true },
    function (result)
    end
  )
  vim.system(
    {
      "./build/tests/unit-tests",
      case,
      "-c",
      section
    },
    { text = true },
    function (result)
      vim.schedule(function()
        local f = assert(io.open("./build/log.txt", "w"))
        f:write(result.stdout)
        f:close()
      end)
      vim.schedule(function()
        local qf = vim.fn.getqflist({
          lines = vim.split(result.stdout, "\n"),
          efm = "%f:%l:%m"
        })
        vim.fn.setqflist({}, "r", qf)
        vim.cmd("copen")
      end)
    end
  )
  print(current_section())
end



function M.setup(opts)
  opts = opts or {}

  vim.api.nvim_create_user_command("RunScenario", M.run_scenario, {})

  local keymap = opts.keymap or '<leader>tt'

  vim.keymap.set('n', keymap, M.run_scenario, {
    desc = "run scenario",
    silent = true
  })
end

return M
