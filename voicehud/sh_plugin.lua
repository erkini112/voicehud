local PLUGIN = PLUGIN

PLUGIN.name = "HUD de Voz"
PLUGIN.author = "Javi"
PLUGIN.description = "Muestra un HUD dinámico cuando alguien habla, mostrando el nivel de voz y el modelo del personaje. Compatibilizado para Helix - Clone Wars Nexxo."

PLUGIN.voiceHUDDelay = .5 -- Tiempo en segundos que el HUD tarda en desaparecer después de dejar de hablar

ix.util.Include("cl_panels.lua")
ix.util.Include("cl_hooks.lua")