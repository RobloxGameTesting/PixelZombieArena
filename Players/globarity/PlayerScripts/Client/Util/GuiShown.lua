local v = {}
local GuiShown = {}

function GuiShown.newFrame()
	table.clear(v)
end

local function check(parent)
	local v2 = v[parent]

	if v2 ~= nil then
		return v2
	end

	local parent2 = parent.Parent
	local v3

	if parent:IsA("GuiObject") then
		v3 = parent.Visible

		if v3 then
			if parent2 == nil then
				v3 = false
			else
				v3 = check(parent2)
			end
		end
	elseif parent:IsA("LayerCollector") then
		v3 = parent.Enabled and parent2 ~= nil
	elseif parent:IsA("BasePlayerGui") then
		v3 = true
	elseif parent2 == nil then
		v3 = false
	else
		v3 = check(parent2)
	end

	v[parent] = v3
	return v3
end

GuiShown.check = check

return GuiShown