-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Associate Django template files with htmldjango filetype
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  pattern = "*.html",
  callback = function(args)
    if args.match:find("/templates/", 1, true) then
      vim.bo[args.buf].filetype = "htmldjango"
    end
  end,
})

-- Associate EJS files with ejs filetype
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  pattern = { "*/views/*.ejs" },
  command = "set filetype=ejs",
})

-- Hyprlang LSP
vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
  pattern = { "*.hl", "hypr*.conf", "hypr/*.conf" },
  callback = function()
    vim.lsp.start({
      name = "hyprlang",
      cmd = { "hyprls" },
      root_dir = vim.fn.getcwd(),
    })
  end,
})

-- Project-specific Server Start
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local cwd = vim.fn.getcwd()

    -- Godot Project Listener
    local gdproject = io.open(cwd .. "/project.godot", "r")
    if gdproject then
      io.close(gdproject)
      local socket = cwd .. "/.godothost"
      pcall(vim.fn.serverstart, socket)
    end

    -- Unity Project Listener
    local assets = io.open(cwd .. "/Assets", "r")
    local project_settings = io.open(cwd .. "/ProjectSettings", "r")

    if assets and project_settings then
      io.close(assets)
      io.close(project_settings)

      local socket = "/tmp/nvimsocket"
      pcall(vim.fn.serverstart, socket)
    end
  end,
})

-- Harden gopass secret buffers: never write swap, backup, undo, or shada to disk
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  desc = "Disable swap/backup/undo/shada for gopass secret buffers",
  group = vim.api.nvim_create_augroup("gopass-secure-buffer", { clear = true }),
  pattern = "/dev/shm/gopass*",
  callback = function()
    vim.opt_local.swapfile = false
    vim.opt_local.backup = false
    vim.opt_local.writebackup = false
    vim.opt_local.undofile = false
    vim.opt_local.shada = ""
  end,
})
