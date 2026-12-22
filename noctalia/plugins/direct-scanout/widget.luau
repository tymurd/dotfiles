--!nonstrict
-- Bright bolt + monitor name(s) while direct scanout is active, dim bolt otherwise.
-- Hyprland has no event for this, so poll hyprctl. The tooltip lists every monitor.
noctalia.setUpdateInterval(2000)

local pending = false

local function show(active, tooltip)
	local on = #active > 0
	barWidget.setGlyph(on and "bolt-filled" or "bolt-off")
	barWidget.setGlyphColor(on and "on_surface" or "on_surface_variant")
	barWidget.setColor("on_surface")
	barWidget.setText(table.concat(active, " "))
	barWidget.setTooltip(tooltip)
end

local function reasons(list)
	if type(list) ~= "table" or #list == 0 then
		return "inactive"
	end
	return "blocked: " .. string.lower(table.concat(list, ", "))
end

function update()
	if pending then
		return
	end
	pending = noctalia.runAsync({ "hyprctl", "-j", "monitors" }, function(result)
		pending = false
		local ok, monitors = pcall(noctalia.json.decode, result.stdout)
		if result.exitCode ~= 0 or not ok or type(monitors) ~= "table" then
			show({}, "Direct scanout: could not read hyprctl")
			return
		end
		local active, rows = {}, {}
		for _, m in ipairs(monitors) do
			-- directScanoutTo is the scanned-out window's address, "0" when there is none
			local on = tostring(m.directScanoutTo or "0") ~= "0"
			if on then
				table.insert(active, m.name)
			end
			table.insert(rows, { m.name, on and "direct scanout" or reasons(m.directScanoutBlockedBy) })
		end
		show(active, rows)
	end)
end
