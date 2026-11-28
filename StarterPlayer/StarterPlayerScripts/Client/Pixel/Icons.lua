local Kit = require(script.Parent.Parent.UI.Kit)
local IconAtlas = require(script.Parent.Parent.UI.IconAtlas)

local function paint(object, p, p2: string?): boolean
	if not p2 then
		return false
	end

	local v = object:get("icon_" .. p2)
	v = p.Size.Y.Offset > 0 and p.Size.Y.Offset <= 24 and object:get(`icon_{p2}Small`) or v

	if not v then
		return false
	end

	local sheet = object.data.sheets[v.sheet]

	if sheet.content then
		p.ImageContent = sheet.content
	else
		p.Image = sheet.image
	end

	local frame = v.frames[1]
	p.ImageRectOffset = Vector2.new(frame[1], frame[2])
	p.ImageRectSize = Vector2.new(frame[3], frame[4])
	p.ScaleType = Enum.ScaleType.Fit
	p.ResampleMode = Enum.ResamplerMode.Pixelated
	return true
end

return {
	install = function(p, items)
		local setIcon = Kit.setIcon
		function Kit:setIcon(p2: string?)
			if paint(p, self, p2) then
				return
			end

			self.ResampleMode = Enum.ResamplerMode.Default
			setIcon(self, p2)
		end
		local v = {}

		for k, icon in IconAtlas.icons do
			v[`{IconAtlas.atlases[icon.atlas]}|{icon.rect[1]},{icon.rect[2]}`] = k
		end

		local count = 0

		for _, folder in items do
			for _, guiObject in folder:GetDescendants() do
				if not (guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton")) then
					continue
				end

				local x = guiObject.ImageRectOffset.X

				if guiObject.ImageRectSize.X < 0 then
					x += guiObject.ImageRectSize.X
				end

				local v2 = v[`{guiObject.Image}|{x},{guiObject.ImageRectOffset.Y}`]

				if v2 and paint(p, guiObject, v2) then
					count += 1
				end
			end
		end

		print(`[Pixel] HUD icons: {count} swapped`)
		return function()
			Kit.setIcon = setIcon
		end
	end
}