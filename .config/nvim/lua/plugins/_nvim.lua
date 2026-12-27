if vim.uv.available_parallelism() > 4 then
	vim.cmd.packadd("nvim.undotree")
end
