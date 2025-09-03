-- Define el panel visual del HUD de voz
-- Se encarga de renderizar el modelo del jugador, el nombre y el espacio donde está la barra de voz

local PANEL = {}

-- Inicialización del panel
function PANEL:Init()
    self:SetSize(300, 80)
    self:DockPadding(5, 5, 5, 5)

    -- Mostrar el modelo 3D del jugador (con bodygroups y skin correctos)
    self.modelPanel = self:Add("DModelPanel")
    self.modelPanel:SetSize(64, 64)
    self.modelPanel:SetPos(5, 8)
    self.modelPanel.LayoutEntity = function(_, ent)
        ent:SetAngles(Angle(0, 0, 0))
    end
    self.modelPanel:SetFOV(35)

    -- Mostrar el nombre del personaje
    self.nameLabel = self:Add("DLabel")
    self.nameLabel:SetFont("ixMediumFont")
    self.nameLabel:SetPos(80, 15)
    self.nameLabel:SetSize(200, 20)
    self.nameLabel:SetText(L("voicehud_unknown")) -- Por defecto

    -- Ecualizador de voz
    self.voiceEQ = self:Add("DPanel")
    self.voiceEQ:SetPos(80,45)
    self.voiceEQ:SetSize(200, 20)

    -- Configuración del ecualizador
    self.voiceEQ.bars = {}
    self.voiceEQ.numBars = 15
    self.voiceEQ.maxHeight = self.voiceEQ:GetTall()
    self.voiceEQ.spacing = 3

    for i = 1, self.voiceEQ.numBars do
        self.voiceEQ.bars[i] = 0
    end

    -- Paint del ecualizador
    self.voiceEQ.Paint = function(s, w, h)
        local barWidth = (w - (s.spacing * (s.numBars - 1))) / s.numBars

        for i = 1, s.numBars do
            local barHeight = s.bars[i]
            local x = (i - 1) * (barWidth + s.spacing)
            local y = h - barHeight

            surface.SetDrawColor(50, 200, 50, 255)
            surface.DrawRect(x, y, barWidth, barHeight)
        end
    end

    -- Think para animar el ecualizador
    self.voiceEQ.Think = function(s)
        if self.ply and self.ply:IsSpeaking() then
            -- Jugador hablando -> animación aleatoria
            for i = 1, s.numBars do
                local target = math.random(s.maxHeight * 0.2, s.maxHeight)
                s.bars[i] = Lerp(0.2, s.bars[i], target)
            end
        else
            -- No hablando -> reducir suavemente
            for i = 1, s.numBars do
                s.bars[i] = Lerp(0.2, s.bars[i], 0)
            end
        end
    end
end

-- Devuelve la posición de la cabeza del modelo: attachment "eyes" si existe, si no el hueso de la cabeza, si no el centro del modelo
function PANEL:GetHeadPos(ent)
    if not IsValid(ent) then return nil end

    -- 1) Attachment "eyes"
    local attachId = ent:LookupAttachment("eyes")
    if attachId and attachId > 0 then
        local att = ent:GetAttachment(attachId)
        if att and att.Pos then
            return att.Pos
        end
    end

    -- 2) Hueso de cabeza
    local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
    if bone then
        local pos = ent:GetBonePosition(bone)
        if pos then
            return pos
        end
    end

    -- 3) Fallback: centro del render bounds
    local mn, mx = ent:GetRenderBounds()
    return (mn + mx) * 0.5
end

-- Ancla la cámara del DModelPanel a la cabeza manteniendo la distancia actual (offset)
function PANEL:AnchorModelToHead()
    if not IsValid(self.modelPanel) then return end
    local mp = self.modelPanel
    local ent = mp.Entity
    if not IsValid(ent) then return end

    local headPos = self:GetHeadPos(ent)
    if not headPos then return end

    local camOffset = Vector(30, 15, 0)
    mp:SetLookAt(headPos)
    mp:SetCamPos(headPos + camOffset)

    -- Guardamos por si el DModelPanel no expusiera los getters en alguna versión
    self._lastCamPos = headPos + camOffset
    self._lastLookAt = headPos
end

-- Aplica/retira el "modo silueta negra" sin depender de materiales de debug
local function ApplyUnknownSilhouette(ent, enable)
    if not IsValid(ent) then return end

    if enable then
        -- Forzamos render completamente negro y sin luz de motor
        ent.RenderOverride = function(e)
            render.SuppressEngineLighting(true)
            render.SetColorModulation(0, 0, 0)
            e:DrawModel()
            render.SetColorModulation(1, 1, 1)
            render.SuppressEngineLighting(false)
        end
    else
        -- Restaurar render normal
        ent.RenderOverride = nil 
        ent:SetMaterial("")
        ent:SetColor(color_white)
    end
end

-- Asigna un jugador al panel
function PANEL:SetPlayer(ply)
    self.ply = ply

    local localChar = LocalPlayer():GetCharacter()
    local char = ply:GetCharacter()
    local knows = (char and localChar and localChar:DoesRecognize(char))

    -- Nombre
    self.nameLabel:SetText(knows and (char:GetName() or L("voicehud_unknown")) or L("voicehud_unknown"))

    -- Modelo con bodygroups y skin correctos
    local mdl = IsValid(ply) and ply:GetModel() or "models/Humans/Group01/male_07.mdl"
    self.modelPanel:SetModel(mdl)

    local ent = self.modelPanel.Entity
    if not IsValid(ent) then return end

    -- Copiar bodygroups
    for i = 0, ent:GetNumBodyGroups() - 1 do
        ent:SetBodygroup(i, ply:GetBodygroup(i))
    end

    -- Copiar skin
    ent:SetSkin(ply:GetSkin() or 0)

    -- Aplicar silueta si es desconocido
    ApplyUnknownSilhouette(ent, not knows)
    
    -- Anclar a la cabeza tras aplicar modelo/bodygroups/skin (defer 0 para asegurar entidad válida)
    timer.Simple(0, function()
        if IsValid(self) then
            self:AnchorModelToHead()
        end
    end)
end

-- Registramos el panel en VGUI
vgui.Register("ixVoiceHUDPanel", PANEL, "DPanel")