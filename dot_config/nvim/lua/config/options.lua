vim.g.lazygit_config = false

vim.g.snacks_animate = false
vim.g.lazyvim_check_order = false

vim.opt.ignorecase = true
vim.opt.mouse = "a"
vim.opt.autoindent = true

vim.opt.number = false
vim.opt.relativenumber = false
vim.opt.scrolloff = 8

vim.opt.clipboard = "unnamedplus"

local has_osc52, osc52 = pcall(require, "vim.ui.clipboard.osc52")
if has_osc52 then
	vim.g.clipboard = {
		name = "OSC 52",
		copy = {
			["+"] = osc52.copy("+"),
			["*"] = osc52.copy("*"),
		},
		paste = {
			["+"] = osc52.paste("+"),
			["*"] = osc52.paste("*"),
		},
	}
end
