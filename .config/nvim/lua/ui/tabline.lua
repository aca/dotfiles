local api, fn = vim.api, vim.fn
local group = api.nvim_create_augroup("MyTabline", {})

local function colors()
	api.nvim_set_hl(0, "MyTabCurrent", { fg = "#7a7a7a", italic = true })
	api.nvim_set_hl(0, "MyTabVisible", { fg = "#555555", italic = true })
	api.nvim_set_hl(0, "MyTabHidden", { fg = "#3a3a3a", italic = true })
	api.nvim_set_hl(0, "MyTabPage", { fg = "#3a3a3a" })
	api.nvim_set_hl(0, "MyTabFill", { bg = "none" })
end
colors()
api.nvim_create_autocmd("ColorScheme", { group = group, callback = colors })

local unnamed = 0
local function unnamed_label(buf)
	local kind = vim.bo[buf].buftype
	if kind == "quickfix" then
		return fn.getqflist({ qfbufnr = 1 }).qfbufnr == buf and "*quickfix*" or "*location*"
	end
	local mark = (kind == "nofile" or kind == "acwrite") and "!" or "*"
	if not vim.b[buf].tabline_id then
		unnamed = unnamed + 1
		vim.b[buf].tabline_id = unnamed
	end
	local id = vim.b[buf].tabline_id
	return id == 1 and mark or mark .. "(" .. id .. ")"
end

local function list_buffers()
	local items, positions = {}, {}
	for _, buf in ipairs(api.nvim_list_bufs()) do
		if fn.buflisted(buf) == 1 then
			local path = api.nvim_buf_get_name(buf)
			local name = path == "" and unnamed_label(buf) or path:match("([^/]+/[^/]+)$") or path
			items[#items + 1] = { buf = buf, path = path, name = name }
			positions[buf] = #items
		end
	end

	-- Add one parent at a time only for identical suffixes.
	local changed
	repeat
		changed = false
		local counts = {}
		for _, item in ipairs(items) do
			counts[item.name] = (counts[item.name] or 0) + 1
		end
		for _, item in ipairs(items) do
			if counts[item.name] > 1 then
				local parent = item.path:sub(1, #item.path - #item.name):match("([^/]+/)$")
				if parent then
					item.name = parent .. item.name
					changed = true
				end
			end
		end
	until not changed

	-- Keep full directory names when their initials collide.
	local short = {}
	for _, item in ipairs(items) do
		item.label = fn.pathshorten(item.name)
		short[item.label] = (short[item.label] or 0) + 1
	end
	for _, item in ipairs(items) do
		local label = short[item.label] == 1 and item.label or item.name
		item.width = api.nvim_strwidth(label) + 2
		item.text = "%" .. item.buf .. "@v:lua.MyTabClick@ " .. label:gsub("%%", "%%%%") .. " %X"
	end
	return items, positions
end

local buffers, positions, last
api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufFilePost", "BufWipeout", "BufReadPost" }, {
	group = group,
	callback = function()
		buffers = nil
	end,
})

function _G.MyTabClick(buf)
	api.nvim_set_current_buf(buf)
end

-- Fit whole neighbors around the current label.
local function visible_range(center, width)
	local first, final = center, center
	local free = width - buffers[center].width
	local left = 0
	while first > 1 and left + buffers[first - 1].width <= free / 2 do
		first = first - 1
		left = left + buffers[first].width
	end
	free = free - left
	while final < #buffers and buffers[final + 1].width <= free do
		final = final + 1
		free = free - buffers[final].width
	end
	while first > 1 and buffers[first - 1].width <= free do
		first = first - 1
		free = free - buffers[first].width
	end
	return first, final
end

return function()
	if not buffers then
		buffers, positions = list_buffers()
	end
	local total = fn.tabpagenr("$")
	local page = total > 1 and (" Tab %d/%d "):format(fn.tabpagenr(), total) or ""
	local parts = { "%#MyTabPage#", page, "%#MyTabFill#%=%<" }
	if #buffers == 0 then
		return table.concat(parts)
	end

	-- Keep the last listed buffer in view while a popup has focus.
	local current = api.nvim_get_current_buf()
	if positions[current] then
		last = current
	end
	local first, final = visible_range(positions[last] or 1, vim.o.columns - #page)
	for i = first, final do
		local item = buffers[i]
		local hl = item.buf == current and "Current" or fn.bufwinnr(item.buf) > 0 and "Visible" or "Hidden"
		parts[#parts + 1] = "%#MyTab" .. hl .. "#" .. item.text
	end
	return table.concat(parts)
end
