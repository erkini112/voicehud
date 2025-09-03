-- Escuchamos los eventos de voz (PlayerStartVoice y PlayerEndVoice) y creamos / destruimos los panels del HUD

-- Paneles activos en pantalla (máximo 4)
PLUGIN.ixVoiceActive = PLUGIN.ixVoiceActive or {}
-- Cola de espera
PLUGIN.ixVoiceQueue = PLUGIN.ixVoiceQueue or {}

-- Configuración
PLUGIN.maxVoicePanels = 4

-- Función para recolocar los panels activos
function PLUGIN:ixVoiceHUD_Reposition()
    for k, v in ipairs(self.ixVoiceActive) do
        if IsValid(v) then
            local targetY = ScrH() - (k * (v:GetTall() + 8)) - 100
            local targetX = ScrW() - v:GetWide() - 20
            v:MoveTo(targetX, targetY, 0.2, 0, 0.2)
        end
    end
end

-- Añadir un panel a la cola o activarlo directamente si hay hueco
function PLUGIN:ixVoiceHUD_Add(client)
    if not IsValid(client) then return end

    -- Evitar duplicados en activos
    for _, v in ipairs(self.ixVoiceActive) do
        if v.ply == client then
            v.lastSpoke = CurTime()
            v.fadeAt = nil -- Cancelamos fade si vuelve a hablar
            return
        end
    end

    -- Evitar duplicados en la cola
    for _, v in ipairs(self.ixVoiceQueue) do
        if v.ply == client then
            return 
        end
    end

    -- Crear panel
    local panel = vgui.Create("ixVoiceHUDPanel")
    if not IsValid(panel) then return end

    panel:SetPlayer(client)
    panel.ply = client
    panel.lastSpoke = CurTime()
    panel.fadeAt = nil

    -- Activar directamente o añadir a cola
    if #self.ixVoiceActive < self.maxVoicePanels then
        table.insert(self.ixVoiceActive, panel)
        self:ixVoiceHUD_Reposition()

        -- Animación de entrada desde la derecha
        local startX = ScrW()
        local targetX = ScrW() - panel:GetWide() - 20
        local y = ScrH() - (#self.ixVoiceActive * (panel:GetTall() + 8)) - 100
        panel:SetPos(startX, y)
        panel:MoveTo(targetX, y, 0.3, 0, 0.3)
    else
        table.insert(self.ixVoiceQueue, panel)
        panel:SetVisible(false)
    end
end

-- Cuando un jugador empieza a hablar 
function PLUGIN:PlayerStartVoice(client)
    -- if client == LocalPlayer() then return end -- Comentar si se quiere que uno mismo pueda ver cuándo está hablando
    self:ixVoiceHUD_Add(client)
end

-- Cuando un jugador deja de hablar
function PLUGIN:PlayerEndVoice(client)
    for _, panel in ipairs(self.ixVoiceActive) do
        if IsValid(panel) and panel.ply == client then
            -- Se programa el momento en el que debe desaparecer
            panel.fadeAt = CurTime() + (self.voiceHUDDelay or .5)
            return 
        end
    end
end

-- Think para gestionar expiración y fade out
function PLUGIN:Think()
    for i = #self.ixVoiceActive, 1, -1 do
        local panel = self.ixVoiceActive[i]

        if IsValid(panel) and panel.fadeAt and CurTime() >= panel.fadeAt then
            -- Sacar panel: slide out hacia la derecha
            panel:SetZPos(9999)
            local _, py = panel:GetPos()
            panel:MoveTo(ScrW(), py, 0.3, 0, 0.3, function()
                if IsValid(panel) then panel:Remove() end
            end)

            table.remove(self.ixVoiceActive, i)

            -- Si hay cola, activamos el siguiente
            if #self.ixVoiceQueue > 0 then
                local queued = table.remove(self.ixVoiceQueue, 1)
                if IsValid(queued) then
                    queued:SetVisible(true)
                    table.insert(self.ixVoiceActive, queued)
                    self:ixVoiceHUD_Reposition()

                    -- Animación de entrada
                    local startX = ScrW()
                    local targetX = ScrW() - queued:GetWide() - 20
                    local y = ScrH() - (#self.ixVoiceActive * (queued:GetTall() + 8)) - 100
                    queued:SetPos(startX, y)
                    queued:MoveTo(targetX, y, 0.3, 0, 0.3)
                end
            end

            self:ixVoiceHUD_Reposition()
        end
    end
end