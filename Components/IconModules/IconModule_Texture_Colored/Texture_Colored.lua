-- --------------------
-- TellMeWhen
-- Originally by NephMakes

-- Other contributions by:
--		Sweetmms of Blackrock, Oozebull of Twisting Nether, Oodyboo of Mug'thol,
--		Banjankri of Blackrock, Predeter of Proudmoore, Xenyr of Aszune

-- Currently maintained by
-- Cybeloras of Aerie Peak
-- --------------------


if not TMW then return end

local TMW = TMW
local L = TMW.L
local print = TMW.print

local LMB = LibStub("Masque", true) or (LibMasque and LibMasque("Button"))
local type = type
local bitband = bit.band
local issecretvalue = TMW.issecretvalue

local ColorMSQ, OnlyMSQ

local Texture_Colored = TMW:NewClass("IconModule_Texture_Colored", "IconModule_Texture")

TMW:RegisterDatabaseDefaults({
	profile = {
		ColorMSQ = false,
		OnlyMSQ  = false,
	}
})

if LMB then
	Texture_Colored:RegisterConfigPanel_ConstructorFunc(9, "TellMeWhen_Main_Texture_Colored", function(self)
		self:SetTitle(L["DOMAIN_PROFILE"] .. ": " .. "Masque")
		
		self:BuildSimpleCheckSettingFrame({
			numPerRow = 1,
			function(check)
				check:SetTexts(L["COLOR_MSQ_COLOR"], L["COLOR_MSQ_COLOR_DESC"])
				check:SetSetting("ColorMSQ")
			end,
			function(check)
				check:SetTexts(L["COLOR_MSQ_ONLY"], L["COLOR_MSQ_ONLY_DESC"])
				check:SetSetting("OnlyMSQ")

				check:CScriptAdd("ReloadRequested", function()
					check:SetEnabled(TMW.db.profile.ColorMSQ)
				end)
			end,
		})
	end):SetPanelSet("profile")
end


function Texture_Colored:SetupForIcon(icon)
	self.ShowTimer = icon.ShowTimer
	self:STATE(icon, icon.attributes.calculatedState)
end

function Texture_Colored:VarTexChanged()
	local icon = self.icon
	self:STATE(icon, icon.attributes.calculatedState)
end

local COLOR_UNLOCKED = {
	Color = "ffffffff",
	Texture = "",
	Gray = false,
}

local EvaluateColorValueFromBoolean = C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean

-- Desaturation from a duration's remaining time, matching secretBool = durObj:IsZero().
-- SetDesaturation takes only Scalar secrets, and nothing turns a Toggle boolean into one.
local desatWhenZeroCurve, desatWhenNonzeroCurve
if C_CurveUtil and C_CurveUtil.CreateCurve then
	local function makeCurve(zeroValue, nonzeroValue)
		local curve = C_CurveUtil.CreateCurve()
		curve:SetType(Enum.LuaCurveType.Step)
		curve:AddPoint(0, zeroValue)
		curve:AddPoint(0.001, nonzeroValue)
		return curve
	end
	desatWhenZeroCurve = makeCurve(1, 0)
	desatWhenNonzeroCurve = makeCurve(0, 1)
end

function Texture_Colored:STATE(icon, stateData)
	local color
	if not TMW.Locked then
		color = "ffffffff"
	else
		color = stateData.Color or "ffffffff"
	end

	if stateData.secretBool ~= nil then
		local trueC = TMW:StringToCachedColorMixin(stateData.trueState.Color)
		local falseC = TMW:StringToCachedColorMixin(stateData.falseState.Color)

		self.texture:SetVertexColorFromBoolean(stateData.secretBool, trueC, falseC)

		local trueDesat = trueC.flags.desaturate or false
		local falseDesat = falseC.flags.desaturate or false
		if trueDesat == falseDesat then
			self.texture:SetDesaturated(trueDesat)
		elseif not Enum.SecretCapability then
			self.texture:SetDesaturation(EvaluateColorValueFromBoolean(stateData.secretBool, trueDesat and 1 or 0, falseDesat and 1 or 0))
		elseif stateData.secretBoolDurObj then
			self.texture:SetDesaturation(stateData.secretBoolDurObj:EvaluateRemainingDuration(
				trueDesat and desatWhenZeroCurve or desatWhenNonzeroCurve
			))
		else
			-- Clear it so a desaturation left over from an earlier state doesn't stick.
			self.texture:SetDesaturated(false)
		end
		
		if LMB and ColorMSQ then
			-- This gets set by IconModule_IconContainer_Masque
			local normaltex = icon.normaltex
			if normaltex then
				normaltex:SetVertexColorFromBoolean(stateData.secretBool, trueC, falseC)
			end
		end

		-- Can't evaluate texture overrides from secrets.
		self.texture:SetTexture(icon.attributes.texture)

		return
	end

	local texture = stateData.Texture
	if texture and texture ~= "" then
		texture = TMW.COMMON.Textures:EvaluateTexturePath(texture, self, "VarTexChanged")
		self.texture:SetTexture(texture)
	else
		self.texture:SetTexture(icon.attributes.texture)
	end
	
	local c = TMW:StringToCachedRGBATable(color)

	-- A texture's vertex color alpha is its alpha, and an aura container sets this
	-- texture's alpha from outside this pipeline to hold its underlay opacity. Carry
	-- whatever is there through rather than stamping 1 over it.
	local alpha = self.texture:GetAlpha()
	if issecretvalue(alpha) then
		-- A secret alpha on an ancestor makes GetAlpha secret, and that secret can't go into SetVertexColor.
		alpha = self.texture.tmwUnderlayAlpha or 1
	end

	if not (LMB and OnlyMSQ) then
		self.texture:SetVertexColor(c.r, c.g, c.b, alpha)
	else
		self.texture:SetVertexColor(1, 1, 1, alpha)
	end


	if stateData.Desaturation then
		self.texture:SetDesaturation(stateData.Desaturation)
	else
		self.texture:SetDesaturated(c.flags and c.flags.desaturate or false)
	end
	
	if LMB and ColorMSQ then
		-- This gets set by IconModule_IconContainer_Masque
		local normaltex = icon.normaltex
		if normaltex then
			normaltex:SetVertexColor(c.r, c.g, c.b, 1)
		end
	end
end

Texture_Colored:SetDataListener("CALCULATEDSTATE", Texture_Colored.STATE)


function Texture_Colored:TEXTURE(icon, texture)
	self:STATE(icon, icon.attributes.calculatedState)
end
Texture_Colored:SetDataListener("TEXTURE")

TMW:RegisterCallback("TMW_GLOBAL_UPDATE", function()
	ColorMSQ = TMW.db.profile.ColorMSQ
	OnlyMSQ = TMW.db.profile.OnlyMSQ
end)