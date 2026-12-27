-- ]f / [f: open next/previous file in the current file's directory (natural sort)

local function natural_lt(a, b)
	local ia, ib = 1, 1
	while ia <= #a and ib <= #b do
		local na, nb = a:match('^%d+', ia), b:match('^%d+', ib)
		if na and nb then
			local x, y = tonumber(na), tonumber(nb)
			if x ~= y then
				return x < y
			end
			ia, ib = ia + #na, ib + #nb
		else
			local ca, cb = a:sub(ia, ia), b:sub(ib, ib)
			if ca ~= cb then
				return ca < cb
			end
			ia, ib = ia + 1, ib + 1
		end
	end
	return #a - ia < #b - ib
end

local function jump(step)
	local path = vim.api.nvim_buf_get_name(0)
	if path == '' then
		return
	end
	local dir, name = vim.fs.dirname(path), vim.fs.basename(path)

	local files = {}
	for f, t in vim.fs.dir(dir) do
		if t == 'file' or (t == 'link' and vim.fn.isdirectory(dir .. '/' .. f) == 0) then
			files[#files + 1] = f
		end
	end
	table.sort(files, natural_lt)

	local idx
	for i, f in ipairs(files) do
		if f == name then
			idx = i
			break
		end
	end
	if not idx then
		return
	end

	local target = files[idx + step * vim.v.count1]
	if not target then
		vim.notify(step > 0 and 'nextfile: last file' or 'nextfile: first file')
		return
	end
	vim.cmd.edit(vim.fn.fnameescape(dir .. '/' .. target))
end

vim.keymap.set('n', ']f', function() jump(1) end, { desc = 'next file in dir' })
vim.keymap.set('n', '[f', function() jump(-1) end, { desc = 'prev file in dir' })
