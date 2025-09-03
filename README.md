# VoiceHUD para Helix (Clone Wars / Hogwarts RP)

Un plugin de **Helix** que reemplaza el altavoz de voz clásico de Garry’s Mod por un **HUD dinámico y personalizable**.  
Cuando un jugador habla, aparece un panel con:
- Modelo 3D del personaje (con bodygroups y skin correctos).
- Nombre (si lo reconoces).
- Un **ecualizador animado** que refleja el nivel de voz en tiempo real.

## ✨ Características
- Hasta **4 paneles simultáneos** en pantalla.
- Los paneles se **apilan dinámicamente** y desaparecen con fade-out cuando el jugador deja de hablar.
- Sistema de **silueta negra** para personajes desconocidos.
- **Adaptación automática a cualquier resolución** (escalado por porcentaje de pantalla).
- Ecualizador con **barras dinámicas** que varían con la intensidad de la voz.
- Compatible con **Helix**

## 📦 Instalación
1. Descarga el repositorio o clónalo en tu servidor:
   ```bash
   git clone https://github.com/tuusuario/voicehud-helix.git
   ```
2. Copia la carpeta `voicehud` dentro de:
   ```
   garrysmod/gamemodes/<schema>/plugins/
   ```
3. Reinicia el servidor.

## ⚙️ Configuración
Algunos parámetros clave en `sh_plugin.lua`:
- `PLUGIN.voiceHUDDelay` → Tiempo (segundos) que el HUD tarda en desaparecer después de dejar de hablar. *(por defecto: `0.75`)*
- `PLUGIN.maxVoicePanels` → Número máximo de paneles simultáneos en pantalla. *(por defecto: `4`)*

DISCLAIMER: No es seguro que 4 HUDs se ajusten a la disposición del HUD de tu servidor. Ajustar según necesidad

El HUD **se adapta automáticamente** a la resolución del cliente, por lo que no necesitas ajustar tamaños manualmente.

## 🖼️ Ejemplo
![Preview](docs/preview.png)  
*(Ejemplo del HUD en acción, con barras animadas y modelo del jugador.)*

## 🛠️ Desarrollo
El plugin está compuesto por:
- `sh_plugin.lua` → Registro del plugin y configuración global.
- `cl_hooks.lua` → Manejo de eventos de voz (`PlayerStartVoice` / `PlayerEndVoice`).
- `cl_panels.lua` → Definición del panel de HUD, renderizado del modelo y ecualizador.
- `languages/sh_english.lua` y `languages/sh_spanish.lua` → Traducciones.

### Flujo de funcionamiento
1. Cuando un jugador empieza a hablar → se lanza `PlayerStartVoice` → se genera un panel.
2. Mientras habla → se actualiza el ecualizador con `VoiceVolume()`.
3. Cuando deja de hablar → se inicia un temporizador (`voiceHUDDelay`) → el panel se desvanece y se recolocan los restantes.

## Posibles ajustes a realizar (queda en manos del programador personal)
- 🎨 Añadir más estilos de visualización seleccionables por el jugador.
- 🔧 Configuración desde el menú de Helix (`ix.config`) para personalizar colores y posiciones.
- 📊 Animaciones más fluidas con interpolación.

## 👨‍💻 Créditos
- **Desarrollador:** Javi  
- Framework: [Helix](https://github.com/NebulousCloud/helix)  

## 📄 Licencia
Este proyecto se distribuye bajo la licencia **MIT**.  
Puedes usarlo, modificarlo y redistribuirlo libremente, siempre que mantengas los créditos originales.
