-- vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
vim.opt.smartindent = false
vim.opt.autoindent = false
vim.o.autoread = true

vim.opt.nu = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.o.winborder = "rounded"

-- vim.o.foldmethod = "expr"
-- vim.o.foldexpr = "nvim_treesitter#foldexpr()"

-- Enable showing inline diagnositc
vim.diagnostic.config({ virtual_text = true, severity_sort = true })

vim.opt.swapfile = false
vim.opt.backup = false
vim.fn.mkdir(os.getenv("HOME") .. "/.nvim/undodir", "p") -- persistent undo needs the dir to exist
vim.opt.undodir = os.getenv("HOME") .. "/.nvim/undodir"
vim.opt.undofile = true
vim.opt.colorcolumn = "120"

vim.opt.incsearch = true
vim.opt.termguicolors = true

vim.opt.mouse = "nv"
vim.opt.mousemodel = "extend"
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 8
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 2000
vim.opt.timeoutlen = 800

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.formatoptions = "croq"

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.cursorline = true
-- vim.cmd("let g:rnvimr_enable_picker = 1")

vim.filetype.add({
  extension = {
    bpt = "xml", -- treat bpt as xml
  },
  filename = {
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
  },
  pattern = {
    [".*ansible(.*/?)%w*.ya?ml"] = "yaml.ansible", -- treat ansible directory as ansible playbooks
  },
})
