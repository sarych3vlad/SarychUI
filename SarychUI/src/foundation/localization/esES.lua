do

-- SarychUI esES Localization

local L = {
	["ui.personal_resources.auras_alignment"] = "Alineación de las auras",
	["ui.personal_resources.auras_flash"] = "Parpadeo de Blizzard",
	["ui.personal_resources.auras_flash_desc"] = "Alterna la opacidad durante los últimos 31 segundos, como los beneficios de Blizzard. Independiente de la espiral y del texto.",
	["ui.personal_resources.auras_desc"] = "Muestra beneficios sobre tu personaje lanzados por él mismo. Se usa la duración total, no el tiempo restante. Excluye efectos permanentes y ajenos. El texto usa la extensión de reutilizaciones y temporizadores.",
	["ui.personal_resources.auras_title"] = "Auras del personaje",
	["ui.personal_resources.auras_duration"] = "Duración inferior (s)",
	["ui.personal_resources.auras_cooldown"] = "Espiral de reutilización",
	["ui.personal_resources.auras_text"] = "Texto del temporizador",}
L["ui.plates_auras.only_my_auras"] = "Mostrar solo mis auras"
L["ui.plates_auras.only_my_auras_desc"] = "Muestra en todas las categorías solo las auras aplicadas por tu personaje. Tiene prioridad sobre los permisos para otros lanzadores y la opción «Quitar restricciones»."
L["ui.plates_auras.unregistered_debuffs"] = "Mostrar todos los perjuicios no registrados"
L["ui.plates_auras.unregistered_debuffs_desc"] = "Muestra tus perjuicios no registrados. Activa «Quitar restricciones» para incluir los de otros jugadores."
L["ui.plates_auras.unregistered_others"] = "Quitar restricciones"
L["ui.plates_auras.unregistered_others_desc"] = "Muestra los perjuicios no registrados de cualquier origen, incluidos los de otros jugadores. Los hechizos registrados conservan sus ajustes."
L["ui.nameplates.legion_auto_name"] = "Tamaño de nombre de Legion"
L["ui.nameplates.gcd_show_pets"] = "Mostrar en mascotas"
L["ui.nameplates.gcd_anchor_name"] = "Anclar al nombre"
L["ui.nameplates.gcd_name_side"] = "Lado del anclaje"
L["ui.nameplates.gcd_name_left"] = "Izquierda (teniendo en cuenta la distancia)"
L["ui.nameplates.gcd_name_right"] = "Derecha del nombre"
L["ui.nameplates.legion_width"] = "Ancho de barras"
L["ui.nameplates.legion_health_height"] = "Altura de salud"
L["ui.nameplates.legion_cast_height"] = "Altura de lanzamiento"
L["ui.nameplates.legion_name_size"] = "Tamaño del nombre"
L["ui.nameplates.legion_class_health"] = "Salud por color de clase"
L["ui.nameplates.legion_show_cast"] = "Barra de lanzamiento"
L["ui.nameplates.legion_name_alignment"] = "Alineación del nombre"
L["ui.nameplates.legion_name_left"] = "Izquierda"
L["ui.nameplates.legion_name_center"] = "Centro"
L["ui.nameplates.legion_name_right"] = "Derecha"
L["ui.nameplates.legion_limit_name"] = "Limitar el ancho del nombre"
L["ui.nameplates.legion_expand_target_name"] = "Expandir el nombre del objetivo"
L["ui.nameplates.legion_preview_cast"] = "Bola de Fuego"
L["ui.nameplates.legion_reset"] = "Restablecer apariencia Legion"
L["ui.player_resources.bar_texture"] = "Textura"
L["ui.player_resources.border_intensity"] = "Intensidad del borde"
L["ui.player_resources.texture_default"] = "Predeterminada"
L["ui.player_resources.texture_legion"] = "Legion"
L["ui.infinite_ignore.statistics_total"] = "Entradas totales: %d"
L["ui.infinite_ignore.statistics_server"] = "En el servidor: %d"
L["ui.infinite_ignore.statistics_local"] = "Solo locales: %d"
L["ui.infinite_ignore.title"] = "Ignorar sin límite"
L["ui.infinite_ignore.purpose"] = "Una lista adicional de ignorados sin límite de entradas."
L["ui.infinite_ignore.enable_desc"] = "Usar la lista adicional. Al desactivarla, solo se aplica la lista del servidor; las entradas guardadas se conservan hasta borrarlas."
L["ui.infinite_ignore.clear"] = "Vaciar lista"
L["ui.infinite_ignore.clear_desc"] = "Borrar la lista guardada de este reino y facción, y la lista del servidor del personaje actual."
L["ui.infinite_ignore.clear_confirm"] = "¿Borrar toda la lista adicional de este reino y facción y la lista del servidor del personaje actual? No se puede deshacer."
L["ui.infinite_ignore.statistics"] = "Entradas totales: %d\nEn el servidor: %d · Solo locales: %d"
L["ui.infinite_ignore.storage"] = "Compartida entre tus personajes del mismo reino y facción. Las entradas nuevas se guardan localmente. Al desactivar la extensión, se conservan pero dejan de aplicarse."
L["ui.infinite_ignore.conflict"] = "Desactiva el addon independiente IgnoreMore y ejecuta /reload para usar esta extensión."
L["ui.infinite_ignore.invalid"] = "Introduce el nombre del jugador que quieres ignorar."
L["ui.infinite_ignore.self"] = "No puedes ignorarte a ti mismo."
L["ui.infinite_ignore.already"] = "Ya estás ignorando a %s."
L["ui.infinite_ignore.added"] = "%s añadido a la lista adicional de ignorados."
L["ui.infinite_ignore.removed"] = "%s eliminado de la lista de ignorados."
L["ui.infinite_ignore.missing"] = "Este jugador no está en la lista de ignorados."
L["ui.cc.location.nameplateAuras"] = "Auras de placas de nombre"
L["ui.cc.nameplate_auras_exempt"] = "Excepción para auras de placas de nombre"
L["ui.cc.aura_tracking_exempt"] = "Excepción para el seguimiento de auras"
L["ui.cc.nameplate_auras_exempt_desc"] = "Mostrar los temporizadores de las auras de placas de nombre sin aplicar el tamaño y la escala mínimos de los iconos."
L["ui.cc.aura_tracking_exempt_desc"] = "Mostrar los temporizadores de auras rastreadas sin aplicar el tamaño y la escala mínimos de los iconos."
L["ui.cc.personal_resources_exempt"] = "Excepción para el indicador de recursos personales"
L["ui.cc.personal_resources_exempt_desc"] = "Mostrar temporizadores de recursos personales sin limitar el tamaño ni la escala de los iconos."
L["ui.cc.location.personalResources"] = "Indicador de recursos personales"

L["ui.personal_resources.runes_title"] = "Runas del caballero de la Muerte"
L["ui.personal_resources.combo_title"] = "Puntos de combo"
L["ui.personal_resources.combo_anchor"] = "Anclaje"
L["ui.personal_resources.combo_y"] = "Desplazamiento Y"
L["ui.personal_resources.combo_spacing"] = "Separación entre iconos"
L["ui.personal_resources.combo_points"] = "Mostrar puntos de combo"

L["ui.bags.position_settings"] = "Ajustes de posición"

L["ui.bags.position_hint"] = "Activa esta opción para fijar la posición de las bolsas y del banco. Al recargar la interfaz, las ventanas usarán las coordenadas indicadas aquí. Si está desactivada, se guardará la posición al arrastrar las ventanas."

L["ui.profiles.recommended"] = "Perfil recomendado de Sarych"

L["ui.profiles.clean_slate"] = "Desde cero"

L["ui.profiles.export"] = "Exportar perfil"

L["ui.profiles.import"] = "Importar perfil"

L["ui.profiles.import_help"] = "Pega una cadena. El perfil se añadirá a la lista para aplicarlo."

L["ui.profiles.imported"] = "Perfil «%s» añadido. Selecciónalo en la lista y pulsa Aplicar."

L["ui.profiles.invalid"] = "No se pudo leer el perfil. Comprueba la cadena de importación."

L["ui.profiles.version"] = "Versión de perfil no compatible. Usa una versión compatible de SarychUI."

L["ui.profiles.working"] = "Preparando perfil…"

L["ui.profiles.busy"] = "Espera a que termine la transferencia de perfil actual."

L["ui.profiles.too_large"] = "El perfil supera el límite de tamaño de transferencia."

L["ui.class_color_for_health_bar_820c8c62"] = "Color de clase para la barra de salud"

L["ui.ufl.name"] = "UnitFrameLayers"
L["ui.ufl.desc"] = "Muestra las sanaciones entrantes y cuánto daño pueden absorber los escudos. Anima la pérdida de salud."

L["ui.unit_frames.resource_effects"] = "Texturas de la barra de recursos del jugador"

L["ui.unit_frames.player_class_color"] = "Jugador: color de clase"

L["ui.announcements.party_abilities"] = "Anunciar habilidades de aliados"

L["ui.announcements.party_abilities_desc"] = "Usa |cFFFFD700Alt|r + clic izquierdo sobre el icono de una habilidad aliada para enviar el nombre del jugador y su estado (lista o tiempo de reutilización restante) al canal seleccionado. Los iconos de habilidades aliadas deben estar activados."

L["ui.announcements.ability_ready"] = "%s de %s está lista"

L["ui.announcements.ability_cooldown"] = "%s de %s se recarga: %d s"

L["ui.announcements.ability_pending"] = "%s de %s: tiempo de reutilización pendiente"



L["ui.plates_auras.spell_filter"] = "Nombre o ID"
L["ui.search.placeholder"] = "Buscar sección…"

L["ui.search.hint"] = "Acceso rápido"

L["ui.search.examples"] = "Ej.: auras, chat, temporizadores"

L["ui.search.retry"] = "Prueba con otro nombre de sección"

L["ui.search.loading"] = "Buscando…"

L["ui.search.empty"] = "No se encontraron resultados"

L["ui.search.unavailable"] = "La búsqueda no está disponible. Vuelve a abrirla."

L["ui.cc.location.nameplateGCD"] = "GCD en las placas de nombre"

L["ui.nameplates.gcd_anchor"] = "Anclaje"

L["ui.nameplates.gcd_left"] = "A la izquierda de la placa"

L["ui.nameplates.gcd_right"] = "A la derecha de la placa"

L["ui.nameplates.gcd_size"] = "Tamaño del icono"

L["ui.nameplates.gcd_zoom"] = "Recorte del icono (%)"

L["ui.system.reload_note"] = "La aplicación de esto requiere una recarga de la interfaz."

L["ui.system.debug"] = "Depuración"

L["ui.chat.menu_on_input"] = "Mostrar junto al campo de entrada"

L["ui.chat.edge_layout"] = "Chat en los bordes de la pantalla"

L["ui.chat.edge_layout_desc"] = "Permite acercar el fondo del chat a los bordes izquierdo, derecho e inferior. La entrada aparece arriba en lugar de las pestañas, que vuelven al terminar de escribir. El botón del menú mira hacia el centro de la pantalla. La barra de información se desactiva temporalmente."

L["ui.chat.edge_layout_databar"] = "La barra de información está en pausa porque el modo de chat en los bordes está activado. Al desactivarlo, se restauran los ajustes anteriores de la barra."

L["ui.loot_history.disable_auto_open"] = "No abrir la ventana automáticamente"

L["ui.loot_history.disable_auto_open_desc"] = "No abrir el historial durante las tiradas de botín. El historial se sigue guardando; abre la ventana con su botón o /loot."

L["ui.plates_auras.reset_all"] = "Restablecer todo"

L["ui.nameplates.distance_reset_confirm"] = "¿Restablecer todos los ajustes de distancia de las placas para %s?\n\nLa posición, el anclaje al nombre, la fuente, el contorno y la sombra volverán a sus valores predeterminados."

L["ui.plates_auras.second_control"] = "Icono de control adicional"
L["ui.plates_auras.second_control_note"] = "Junto al icono principal se muestra el segundo efecto de control de masas por orden de prioridad."
L["ui.plates_auras.native_colors"] = "Colores originales de los bordes"

L["ui.plates_auras.native_colors_desc"] = "Usa los bordes de perjuicios de Blizzard: magia azul, maldiciones moradas, enfermedades marrones, venenos verdes y efectos sin tipo de disipación rojos. Los efectos beneficiosos no reciben este borde."

L["ui.plates_auras.reset_all_confirm"] = "¿Restablecer todos los ajustes de visualización de auras para %s?\n\nLos tamaños, posiciones, visibilidad y apariencia volverán a sus valores predeterminados. Se conservarán los ajustes de hechizos y del otro tipo de placas."

L["ui.plates_auras.position_parent"] = "anclado a: %s"

L["ui.plates_auras.position_plate"] = "anclado a la placa"

L["ui.plates_auras.position_shared_note"] = "La posición se comparte con %s. Cambiar el desplazamiento mueve ambos grupos."

L["ui.visibility.alt_key"] = "Tecla de Alt Mod"
L["ui.visibility.alt_help"] = "Mantén pulsada la tecla para mostrar los elementos seleccionados. Una tecla normal sustituye su acción habitual mientras el modo esté activo. Pulsa Esc al asignarla para volver a Alt."
L["ui.visibility.alt_text"] = "Texto de salud y maná"
L["ui.visibility.alt_chat"] = "Barra de chat"
L["ui.visibility.shared_key_note"] = "Asigna la misma tecla a todos los tipos de visibilidad - se alternarán juntos."

L["ui.visibility.blacklist_required"] = "Requiere una lista negra de auras del personaje o del grupo activa."
L["ui.visibility.frame_auras_desc"] = "Controla los marcos elegidos en Auras → Auras de marcos → Ocultar auras. Las auras se muestran al inicio. Pulsa una vez para ocultarlas y otra para mostrarlas. Las listas negras funcionan por separado."
L["ui.visibility.frame_auras_required"] = "Activa Ocultar auras en Auras → Auras de marcos y elige al menos un marco."

L["ui.addon_purpose.internal_cooldowns"] = "Muestra activaciones y tiempos de reutilización internos de objetos en la ventana del personaje y las barras de acción."

L["ui.addon_management.open"] = "Abrir complementos"

L["ui.plates_auras.spell_priority_note"] = "Prioridad dentro de una categoría: 1 - la más alta"

L["ui.plates_auras.duplicate_spell_type"] = "Duplicar en otra categoría"
L["ui.plates_auras.copy_from"] = "Copia de «%s»"
L["ui.plates_auras.remove_copy"] = "Eliminar copia"
L["ui.plates_auras.move_spell"] = "Mover a otra categoría"

L["ui.plates_auras.custom_spell_priority"] = "Prioridad personalizada del hechizo"

L["ui.plates_auras.additional_elvui_note"] = "ElvUI cambia el tamaño de las placas, por ejemplo al seleccionar un objetivo. Estos ajustes compensan ese comportamiento."

L["ui.plates_auras.additional_elvui"] = "Ajustes adicionales de ElvUI"

L["ui.plates_auras.preview_enemy"] = "Enemigo"

L["ui.plates_auras.control"] = "Control"

L["ui.plates_auras.cast"] = "Silencio"

L["ui.plates_auras.mobility"] = "Control del movimiento"

L["ui.plates_auras.other"] = "Efectos de combate"

L["ui.loot_preview.necklace"] = "Collar dañado"

L["ui.loot_preview.orb"] = "Orbe congelado"

L["ui.automation.choose_quality"] = "Elige la calidad del objeto"

L["ui.bags.quick_open"] = "Acceso rápido"
L["ui.bags.open_all"] = "Abrir todas las bolsas"
L["ui.bags.open_all_desc"] = "La tecla de la mochila abre y cierra todas las bolsas."
L["ui.bindings.replace_key"] = "La tecla %s ya está asignada a «%s». ¿Quieres reasignarla?"
L["ui.bags.search"] = "Barra de búsqueda"

L["ui.bags.sorting"] = "Ordenación de bolsas"

L["ui.map_panning"] = "Desplazamiento"

L["ui.map_behavior"] = "Comportamiento del mapa"

L["ui.map_zone_tooltip"] = "Información emergente de la zona"

L["ui.map_zone_tooltip_enable"] = "Mostrar información de la zona al pasar el cursor"

L["ui.unit_frames.class_spec_icons"] = "Iconos de clase y especialización"

L["ui.switch_on"] = "Sí"

L["ui.switch_off"] = "No"

L["ui.plates_auras.general"] = "General"

L["ui.plates_auras.cooldown_enabled"] = "Activar indicador circular"

L["ui.plates_auras.cooldown_desc"] = "Mostrar un barrido circular sobre los iconos de aura. Los números del temporizador permanecen visibles."



-- Chat data text labels and tooltip content.

L["ChatData_AFK"] = "Ausente"

L["ChatData_Achievement"] = "Logros"

L["ChatData_Armor"] = "Armadura"

L["ChatData_Attack Power"] = "Poder de ataque"

L["ChatData_Avoidance"] = "Evasión"

L["ChatData_Avoidance Breakdown"] = "Desglose de evasión"

L["ChatData_Bags"] = "Bolsas"

L["ChatData_Character: "] = "Personaje: "

L["ChatData_Combat Time"] = "Tiempo de combate"

L["ChatData_Coords"] = "Coordenadas"

L["ChatData_Crit Chance"] = "Golpe crítico"

L["ChatData_DND"] = "No molestar"

L["ChatData_Deficit:"] = "Déficit:"

L["ChatData_Download"] = "Descarga"

L["ChatData_Durability"] = "Durabilidad"

L["ChatData_Earned:"] = "Ganado:"

L["ChatData_FPS"] = "FPS"

L["ChatData_Friends"] = "Amigos"

L["ChatData_Friends List"] = "Lista de amigos"

L["ChatData_Gold"] = "Oro"

L["ChatData_Guild"] = "Hermandad"

L["ChatData_HP"] = "Sanación"

L["ChatData_Haste"] = "Celeridad"

L["ChatData_Hit"] = "Golpe"

L["ChatData_Hold Shift + Right Click:"] = "Mayús + clic derecho:"

L["ChatData_Honorable Kills"] = "Muertes con honor"

L["ChatData_Latency"] = "Latencia"

L["ChatData_Left Click:"] = "Clic izquierdo:"

L["ChatData_MS"] = "MS"

L["ChatData_Mana Regen"] = "Regeneración de maná"

L["ChatData_Memory"] = "Memoria"

L["ChatData_Miss Chance"] = "Probabilidad de fallo"

L["ChatData_Mitigation By Level: "] = "Reducción de daño por nivel: "

L["ChatData_More addons: %d"] = "Otros addons: %d"

L["ChatData_No Guild"] = "Sin hermandad"

L["ChatData_None"] = "Ninguno"

L["ChatData_Profit:"] = "Beneficio:"

L["ChatData_Reload UI"] = "Recargar interfaz"

L["ChatData_Reset Counters: Hold Shift + Left Click"] = "Reiniciar contadores: Mayús + clic izquierdo"

L["ChatData_Reset Data: Hold Shift + Right Click"] = "Borrar datos: Mayús + clic derecho"

L["ChatData_Resilience"] = "Temple"

L["ChatData_SP"] = "Poder con hechizos"

L["ChatData_SarychUI Config"] = "Opciones de SarychUI"

L["ChatData_Saved Dungeon(s)"] = "Mazmorras guardadas"

L["ChatData_Saved Raid(s)"] = "Bandas guardadas"

L["ChatData_Server: "] = "Reino: "

L["ChatData_Session:"] = "Sesión:"

L["ChatData_Spell/Heal Power"] = "Poder de hechizos / sanación"

L["ChatData_Spent:"] = "Gastado:"

L["ChatData_Time"] = "Hora"

L["ChatData_Toggle Configuration"] = "Abrir o cerrar opciones"

L["ChatData_Total: "] = "Total: "

L["ChatData_Unhittable:"] = "Margen de cobertura de ataques:"

L["ChatData_Upload"] = "Subida"

L["ChatData_Wintergrasp"] = "Conquista del Invierno"

L["ChatData_lvl"] = "nivel"



-- Native settings labels, independent of the game client locale.

L["RaidRoll_Allow_Extra_Rolls"] = "Permitir tiradas extra"

L["RaidRoll_Allow_all_rolls"] = "Aceptar todas las tiradas (p. ej., 1–50)"

L["RaidRoll_Announce_winner_to_guild"] = "Anunciar ganador a la hermandad"

L["RaidRoll_Auto_Announce_Count"] = "Anunciar la cuenta atrás automáticamente"

L["RaidRoll_Auto_Close_Window"] = "Cerrar la ventana automáticamente"

L["RaidRoll_Automatically_open_window_when_new_loot_is_found"] = "Abrir ventana al encontrar nuevo botín"

L["RaidRoll_Catch_Unannounced_Rolls"] = "Registrar tiradas sin anunciar"

L["RaidRoll_Enable_Alt_Mode"] = "Modo de personajes alternativos"

L["RaidRoll_Enable_EPGP_mode"] = "Activar modo EPGP"

L["RaidRoll_Enable_threshold_levels"] = "Activar umbrales"

L["RaidRoll_General_Settings"] = "Ajustes generales"

L["RaidRoll_Give_Higher_Ranks_Priority"] = "Dar prioridad a rangos superiores"

L["RaidRoll_Guild_Rank"] = "Rangos de hermandad"

L["RaidRoll_Multi_Rollers"] = "Registrar tiradas múltiples"

L["RaidRoll_No_countdown"] = "Sin cuenta atrás"

L["RaidRoll_Not_in_Guild"] = "Sin hermandad"

L["RaidRoll_Number not required"] = "No exigir cantidad en la puja"

L["RaidRoll_RR_Enable3Messages"] = "Usar tercer mensaje"

L["RaidRoll_RR_WotLK_Dung_Only"] = "Solo mazmorras WotLK (nombres en inglés)"

L["RaidRoll_Raid_Roll_Display_Settings"] = "Visualización"

L["RaidRoll_Raid_Roll_EPGP_Settings"] = "Ajustes EPGP"

L["RaidRoll_Raid_Roll_Misc_Settings"] = "Varios"

L["RaidRoll_Receive_loot_messages_from_guild"] = "Recibir mensajes de botín de la hermandad"

L["RaidRoll_Set_Extra_Rank_Width"] = "Anchura adicional del rango"

L["RaidRoll_Set_Msg1"] = "Primer mensaje"

L["RaidRoll_Set_Msg2"] = "Segundo mensaje"

L["RaidRoll_Set_Msg3"] = "Tercer mensaje"

L["RaidRoll_Set_Rolling_Time"] = "Duración de la tirada"

L["RaidRoll_Set_Scale"] = "Escala de la ventana"

L["RaidRoll_Show_Class_Colors"] = "Mostrar colores de clase"

L["RaidRoll_Show_Group_Beside_Name"] = "Mostrar número de grupo"

L["RaidRoll_Show_Rank_Beside_Name"] = "Mostrar rango junto al nombre"

L["RaidRoll_Track_Bids"] = "Registrar pujas !bid"

L["RaidRoll_Track_EPGPSays"] = "Registrar mensajes !epgp"

L["RaidRoll_Use_Item_Brackets"] = "Usa [item] para el enlace al objeto en el mensaje."

L["RaidRoll_Use_officer_channel"] = "Usar canal de oficiales"

L["RaidRoll_Main"] = "General"

L["RaidRoll_Messages"] = "Mensajes"

L["RaidRoll_Priorities"] = "Prioridades"

L["RaidRoll_LootWindow"] = "Ventana de botín"

L["Loot_Need"] = "Necesidad"

L["Loot_Greed"] = "Codicia"

L["Loot_Disenchant"] = "Desencantar"

L["Loot_Pass"] = "Pasar"

L["UI_Accept"] = "Aceptar"





-- General

L["SarychUI"] = "SarychUI"

L["General"] = "General"

L["Enable"] = "Activar"

L["Disable"] = "Desactivar"

L["Enabled"] = "Activado"

L["Disabled"] = "Desactivado"

L["Yes"] = "Sí"

L["No"] = "No"

L["Settings"] = "Ajustes"

L["Options"] = "Opciones"

L["Reset"] = "Restablecer"

L["Default"] = "Predeterminado"



-- Sistema / runtime Lua nativo

L["System"] = "Sistema"

L["System_Overview"] = "Resumen"

L["Options_Keybind_Group"] = "Abrir ajustes con una tecla"

L["Options_Keybind_Enable"] = "Activar el atajo de ajustes"

L["Options_Keybind_Key"] = "Tecla para abrir ajustes"

L["Options_Keybind_Desc"] = "Pulsa la tecla asignada para abrir o cerrar los ajustes de SarychUI. Para quitar el atajo, haz clic en el botón de asignación y pulsa Escape."

L["Dll_Detection_Header"] = "Detección de DLL"

L["Dll_Status_Detected"] = "Detectada"

L["Dll_Status_Supported"] = "Compatible"

L["Dll_Status_Incompatible"] = "Incompatible"

L["Dll_Status_Inactive"] = "Inactiva"

L["Dll_Status_NotDetected"] = "No detectada"

L["Dll_Status_Checking"] = "Comprobando..."

L["Dll_Status_NoMarker"] = "Sin marcador Lua"

L["Dll_Status_ApiDetected"] = "API detectada"

L["Dll_Status_WaitingNameplates"] = "Esperando nameplates"

L["Lockdown_Debug_Group"] = "Diagnóstico adicional"

L["Lockdown_Debug_Enable"] = "Activar"

L["Lockdown_Debug_Note"] = "|cFFFFD700Nota:|r activa esta opción cuando Sarych lo pida. El combate normal y los bloqueos en segundo plano no generan informes con esta opción desactivada."

L["Lockdown_Debug_Desc"] = "Diagnosticar acciones bloqueadas y errores Lua relacionados. Al desactivarlo, solo se informa al aparecer la ventana de bloqueo del addon o una ventana Lua con Mostrar errores Lua activado."

L["Options_InCombat_Group"] = "Permitir abrir ajustes en combate"

L["Options_InCombat_Enable"] = "Permitir"

L["Options_InCombat_Desc"] = "|cffff8800Atención:|r abrir ajustes en combate puede causar errores de interfaz e impedir acciones del personaje."

L["Options_InCombat_Note"] = "|cFFFFD700Nota:|r la ventana de opciones puede tocar elementos protegidos de la UI. En combate esto a veces causa bloqueos de acciones, conflictos con otros addons y pérdida de control. Mejor dejarlo desactivado en juego normal."



-- Modules

L["Modules"] = "Módulos"

L["Auto Confirm"] = "Confirmación automática"

L["Crowd Control"] = "Control de masas"

L["Cooldown Text"] = "Reutilizaciones y temporizadores"

L["Font_Path"] = "Ruta de la fuente"

L["Font_Path_Desc"] = "Ruta completa al .ttf (p. ej. Fonts\\FRIZQT__.TTF)"

L["Font_Flags"] = "Estilo de fuente"

L["Font_Flags_Desc"] = "Opciones: NONE, OUTLINE, THICKOUTLINE, MONOCHROMEOUTLINE"

L["Font_Size_Small"] = "Tamaño del texto (< 60s)"

L["Font_Size_Small_Desc"] = "Menos de 60 segundos. El tamaño corresponde a un icono de ancho 36. El texto se ajusta al tamaño del icono."

L["Font_Size_Medium"] = "Tamaño del texto (1:00–9:59)"

L["Font_Size_Medium_Desc"] = "De 1:00 a 9:59. El tamaño corresponde a un icono de ancho 36. El texto se ajusta al tamaño del icono."

L["Font_Size_Large"] = "Tamaño del texto (10 min o más)"

L["Font_Size_Large_Desc"] = "10 minutos o más. El tamaño corresponde a un icono de ancho 36. El texto se ajusta al tamaño del icono."

L["Default_Color"] = "Color de texto predeterminado"

L["Appearance"] = "Apariencia"

L["Display_Conditions"] = "Condiciones de visualización"

L["Behavior"] = "Comportamiento"

L["Min_Scale"] = "Escala mínima"

L["Min_Scale_Desc"] = "Ocultar el texto cuando la escala efectiva del icono sea menor"

L["Min_Icon_Size"] = "Tamaño mínimo del icono"

L["Min_Icon_Size_Desc"] = "Ocultar el texto si el ancho/alto del icono es menor"

L["CC_PartyAbilitiesExempt"] = "Excepción para la extensión de habilidades de grupo"

L["CC_PartyAbilitiesExempt_Desc"] = "Mostrar el temporizador en los iconos de habilidades de grupo sin el límite de escala ni de tamaño mínimo."

L["Hide_On_GCD"] = "Ocultar en GCD"

L["Hide_On_GCD_Desc"] = "Ocultar el texto de reutilización en habilidades con tiempo de reutilización global (GCD ~1.5 s)"

L["Chat"] = "Chat"

L["Error Filter"] = "Filtro de errores"

L["Frame"] = "Marcos"

L["Frames"] = "Marcos"

L["Auras"] = "Auras"

L["Frame Auras"] = "Auras de marcos"

L["Character Auras"] = "Auras del personaje"

L["Focus Combo Points"] = "Puntos de combo en el marco de foco"

L["Focus Combo Points Desc"] = "Mostrar en el marco de foco los puntos de combo acumulados sobre el foco."

L["Poison Icons"] = "Iconos de veneno en vez de armas"

L["Poison Icons Desc"] = "Para pícaros, mostrar el icono del veneno aplicado en vez del icono del arma entre los efectos temporales."

L["Added by suggestion: Hannahmckay"] = "Añadido por sugerencia de: Hannahmckay"

L["MainMenuBar"] = "Barra de acción"

L["MainMenuBar_Description"] = "Personaliza la barra de acción con gestión de atajos y nombres de macros."

L["Enable_Module"] = "Activar módulo"

L["Enable_Module_Desc"] = "Activar o desactivar por completo el módulo de la barra de acción."

L["Hotkeys"] = "Atajos"

L["Color Indication"] = "Indicación por color"

L["Color_Indication_Enabled"] = "Activar indicación por color"

L["Color_Indication_Enabled_Desc"] = "Activar o desactivar la indicación por color de los botones de la barra de acción"

L["Color_Indication_Color"] = "Color e intensidad"

L["Color_Indication_Color_Desc"] = "Elige el color de indicación. La opacidad del selector controla la intensidad del efecto."

L["Color_Cooldown_Enabled"] = "Atenuar en reutilización"

L["Color_Cooldown_Enabled_Desc"] = "Hacer grises los botones cuando estén en reutilización más de 1.5 segundos"

L["Color_Cooldown_Alpha"] = "Alpha de reutilización"

L["Color_Cooldown_Alpha_Desc"] = "Valor de alpha de los botones en reutilización (0 - invisible, 1 - predeterminado)"

L["Color_Mana_Enabled"] = "Azul por recursos insuficientes"

L["Color_Mana_Enabled_Desc"] = "Hacer azules los botones cuando falte maná, energía o ira"

L["Color_Range_Enabled"] = "Rojo fuera de alcance"

L["Color_Range_Enabled_Desc"] = "Hacer rojos los botones cuando el objetivo esté fuera de alcance"

L["Color_Unusable_Enabled"] = "Gris oscuro cuando no se pueda usar"

L["Color_Unusable_Enabled_Desc"] = "Hacer gris oscuro los botones cuando la habilidad no se pueda usar"

L["Interface"] = "Interfaz"

L["Visual"] = "Texto"

L["Hide_Hotkeys"] = "Ocultar atajos"

L["Hide_Hotkeys_Desc"] = "Ocultar el texto de los atajos en los botones de la barra de acción"

L["Show_In_Combat"] = "Mostrar en combate"

L["Show_In_Combat_Desc"] = "Mostrar los atajos durante el combate, aunque estén ocultos"

L["Show_On_Alt"] = "Mostrar con {SUI_MODIFIER}"

L["Show_On_Alt_Desc"] = "Mostrar los atajos al mantener pulsada la tecla {SUI_MODIFIER}"

L["Show_With_Target"] = "Mostrar con objetivo seleccionado"

L["Show_With_Target_Desc"] = "Mientras tengas un objetivo, mostrar los atajos (si están ocultos); se ocultan de nuevo al quitar el objetivo. Funciona con visibilidad en combate y {SUI_MODIFIER}. No afecta a los nombres de macros."

L["Fade_After_Combat"] = "Aparecer/desaparecer suavemente"

L["Fade_After_Combat_Desc"] = "Los atajos aparecen al entrar en combate y se ocultan al salir. No afecta a {SUI_MODIFIER} ni a los cambios de objetivo."

L["Fade_Time"] = "Tiempo de desvanecimiento"

L["Fade_Time_Desc"] = "Tiempo de la transición suave de los atajos (en segundos)"

L["Macros"] = "Macros"

L["Hide_Macro_Names"] = "Ocultar nombres de macros"

L["Hide_Macro_Names_Desc"] = "Ocultar los nombres de macros en los botones de la barra de acción"

L["Hide Hotkeys"] = "Ocultar atajos"

L["Show in Combat"] = "Mostrar en combate"

L["Show on Alt"] = "Mostrar con {SUI_MODIFIER}"

L["Fade After Combat"] = "Desvanecer tras el combate"

L["Fade Time"] = "Tiempo de desvanecimiento"

L["Hide Macro Names"] = "Ocultar nombres de macros"

L["Color Indication Enabled"] = "Activar indicación por color"

L["Cooldown Color"] = "Color de reutilización"

L["Cooldown Alpha"] = "Alpha de reutilización"

L["Mana Color"] = "Color de maná"

L["Range Color"] = "Color de alcance"

L["Unusable Color"] = "Color inutilizable"

L["Show Panels on Alt"] = "Mostrar paneles con {SUI_MODIFIER}"

L["Hide Gryphons"] = "Ocultar grifos"

L["Hide Decorative Elements"] = "Ocultar elementos decorativos"

L["Hide Action Bar Backgrounds"] = "Ocultar fondos de las barras de acción"

L["Hide Shapeshift Backgrounds"] = "Ocultar fondos de la barra de formas"

L["Hide Pet Bar Backgrounds"] = "Ocultar fondos de la barra de mascota"

L["Hide Possess Bar Backgrounds"] = "Ocultar fondos de la barra de posesión"

L["Hide Bonus Bar Textures"] = "Ocultar texturas de la barra adicional"

L["Hide Keyring Button"] = "Ocultar botón del llavero"

L["Hide Page Buttons"] = "Ocultar botones de página"

L["Hide Max Level Bar"] = "Ocultar barra de nivel máximo"

L["Hide Page Numbers"] = "Ocultar números de página"

L["Show Page Numbers in Combat"] = "Mostrar números de página en combate"

L["Show Page Numbers on Alt"] = "Mostrar números de página con {SUI_MODIFIER}"

L["Page Numbers Fade After Combat"] = "Desvanecer números de página tras el combate"

L["Page Numbers Fade Time"] = "Tiempo de desvanecimiento de números de página"

L["Hide Exp Bar"] = "Ocultar barra de experiencia"

L["Show Exp Bar on Alt"] = "Mostrar barra de experiencia con {SUI_MODIFIER}"

L["Show Exp Bar on Gain"] = "Mostrar barra de experiencia al ganar"

L["Exp Bar Fade Time"] = "Tiempo de desvanecimiento de la barra de EXP"

L["Exp Bar Show Time"] = "Tiempo de visualización de la barra de EXP"

L["Hide Rep Bar"] = "Ocultar barra de reputación"

L["Show Rep Bar on Alt"] = "Mostrar barra de reputación con {SUI_MODIFIER}"

L["Show_Reputation_Bar_On_Gain"] = "Mostrar al cambiar la reputación"

L["Show_Reputation_Bar_On_Gain_Desc"] = "Muestra temporalmente la barra de reputación al ganar o perder reputación."

L["Reputation_Bar_Fade_Time"] = "Duración del desvanecimiento de la barra de reputación"

L["Reputation_Bar_Fade_Time_Desc"] = "Duración de la animación de aparición/desaparición de la barra de reputación."

L["Reputation_Bar_Show_Time"] = "Tiempo de visualización de la barra de reputación"

L["Reputation_Bar_Show_Time_Desc"] = "Cuánto tiempo permanece visible la barra de reputación tras un cambio."

L["Button Border Alpha"] = "Alpha del borde de botones"

L["Micro Menu Alpha"] = "Alpha del micromenú"

L["Button Border Alpha Enabled"] = "Activar alpha del borde de botones"

L["Micro Menu Alpha Enabled"] = "Activar alpha del micromenú"

L["Minimap"] = "Minimapa"

L["Nameplates"] = "Placas de nombre"

L["Plates Auras"] = "Auras en placas"

L["Health Indicators"] = "Indicadores de salud"

L["Health Indicators Desc"] = "Elige el sistema de indicadores de salud / placas de nombre."

L["Health Indicator Type"] = "Tipo de indicador de salud"

L["Health Indicator Type Desc"] = "ElvUI usa las placas de nombre integradas de ElvUI. Classic WoW usa las placas de nombre predeterminadas de Blizzard."

L["Nameplate Scale"] = "Escala"

L["Nameplate Scale Desc"] = "Escala de las placas de salud clásicas de WoW."

L["Classic WoW Nameplates"] = "Aspecto predeterminado"

L["ElvUI Nameplates"] = "ElvUI"

L["Plates Auras Profile Edit"] = "Editando ajustes de visualización para: %s"

L["Health Indicators Reload Notice"] = "Es necesario recargar la interfaz para aplicar por completo el cambio de tipo de indicador de salud."

L["Open ElvUI NamePlates Settings"] = "Ajustes"

L["Open ElvUI NamePlates Settings Desc"] = "Abrir la ventana de configuración de ElvUI NamePlates (/enp)."

L["Map"] = "Mapa del mundo"

L["World Map"] = "Mapa del mundo"

L["Open Mapster Settings"] = "Abrir ajustes de Mapster"

L["Open Mapster Settings Desc"] = "Abrir la ventana de configuración de Mapster (/mapster)."

L["Open Carbonite Settings"] = "Abrir ajustes de Carbonite"

L["SarychUI Thanks"] = "|cFFFFD700Agradecimientos:|r Hannahmckay, Dismoral (Евгений), gluconaft, Vuren, rtr_, bezdomen, textenter, Avdosy, suprematist, snippi, bonjourepta"

L["ui.info.boosty_supporters"] = "|cFFF15F2Cboosty:|r fp, Avdosy, big enough, bezdomen"

L["Nameplate Distance"] = "Activar visualización de distancia"

L["Nameplate Distance Desc"] = "Requiere nameplate_range.dll. Estado: Sistema."

L["Nameplate Distance Tab"] = "Distancia de placas"

L["Nameplate Distance Font Desc"] = "Fuente del texto de distancia en las placas de nombre."

L["Nameplate Distance Font Size Desc"] = "Tamaño de fuente del texto de distancia."

L["Nameplate Distance Offset X Desc"] = "Desplazamiento horizontal del texto de distancia."

L["Nameplate Distance Offset Y Desc"] = "Desplazamiento vertical del texto de distancia."

L["Font Size"] = "Tamaño de fuente"

L["Position X"] = "Posición X"

L["Position Y"] = "Posición Y"

L["Font Outline"] = "Contorno de fuente"

L["Nameplate Distance Font Outline Desc"] = "Estilo de contorno del texto de distancia (mismas opciones que ElvUI NamePlates)."

L["Shadow X"] = "Sombra X"

L["Shadow Y"] = "Sombra Y"

L["Nameplate Distance Shadow X Desc"] = "Desplazamiento horizontal de la sombra del texto de distancia."

L["Nameplate Distance Shadow Y Desc"] = "Desplazamiento vertical de la sombra del texto de distancia."

L["None"] = "Ninguno"

L["Reload UI"] = "Recargar interfaz"

L["Reload UI Desc"] = "Ejecuta /reload para aplicar los cambios."

L["Tools"] = "Otros"

L["EasyGlyph"] = "Iconos de glifos"

L["EasyGlyph_Enable"] = "Reemplazar iconos de glifos"

L["EasyGlyph_Desc"] = "Muestra iconos de hechizos del juego en Talented, la ventana de glifos y los objetos."

L["EasyGlyph_SkipItems"] = "No cambiar en objetos"

L["EasyGlyph_SkipItems_Desc"] = "Mantiene los iconos de glifos predeterminados en bolsas, vendedores y otras vistas de objetos. El marco de glifos sigue usando los iconos personalizados."



-- Module Descriptions

L["Auto Confirm module automatically confirms various dialogs."] = "El módulo de confirmación automática confirma varios diálogos."

L["Crowd Control module displays CC effects on your screen."] = "El módulo de control de masas muestra efectos de CC en pantalla."

L["Chat module enhances the chat interface with additional features."] = "El módulo de chat mejora la interfaz del chat con funciones adicionales."

L["Error Filter module filters out annoying error messages."] = "El módulo de filtro de errores oculta mensajes de error molestos."

L["Frame module allows you to move and customize unit frames."] = "El módulo de marcos permite mover y personalizar los marcos de unidad."

L["Main Menu Bar module customizes the main action bar."] = "El módulo de la barra principal personaliza la barra de acción principal."

L["Minimap module enhances and customizes the minimap."] = "El módulo del minimapa mejora y personaliza el minimapa."

L["Plates Auras module displays auras on nameplates."] = "El módulo de auras en placas muestra auras en las placas de nombre."

L["Tools module provides various utility functions."] = "El módulo Otros ofrece varias funciones de utilidad."



-- Module description keys for options

L["Frames_Description"] = "Ajustes de modificación de marcos de unidad"

L["Auras_Description"] = "Ocultación de auras, resaltado de disipar y gestión del marco de beneficios del jugador"

L["Minimap_Description"] = "Ajustes del minimapa"

L["Chat_Description"] = "Ajustes de chat y mensajes"

L["Tools_Description"] = "Varias herramientas y utilidades"

L["MainMenuBar_Description"] = "Ajustes de la barra de comandos principal y de las barras de acción"

L["CooldownText_Description"] = "Ajustes de texto de reutilización y temporizadores"

L["Automation_Description"] = "Automatización de varias acciones del juego"



-- Auto Confirm

L["Confirm Loot"] = "Confirmar botín"

L["Automatically confirm loot rolls."] = "Confirmar automáticamente las tiradas de botín."

L["Confirm Bind"] = "Confirmar vinculación"

L["Automatically confirm binding items."] = "Confirmar automáticamente la vinculación de objetos."

L["Confirm Delete"] = "Confirmar eliminación"

L["Automatically confirm item deletion."] = "Confirmar automáticamente la eliminación de objetos."

L["Confirm Quest"] = "Confirmar misión"

L["Automatically confirm quest dialogs."] = "Confirmar automáticamente los diálogos de misión."



-- Crowd Control

L["Show Icon"] = "Mostrar icono"

L["Show CC icon when you are affected by crowd control."] = "Mostrar el icono de CC cuando estés afectado por control de masas."

L["Icon Size"] = "Tamaño del icono"

L["Size of the CC icon."] = "Tamaño del icono de CC."

L["Icon Position"] = "Posición del icono"

L["Position of the CC icon on screen."] = "Posición del icono de CC en pantalla."

L["Show Timer"] = "Mostrar temporizador"

L["Show remaining time on CC effects."] = "Mostrar el tiempo restante de los efectos de CC."



-- Chat

L["Chat Bar"] = "Barra de chat"

L["Enable chat bar with quick channel buttons."] = "Activar la barra de chat con botones rápidos de canal."

L["Position"] = "Posición"

L["Chat bar position."] = "Posición de la barra de chat."

L["Timestamps"] = "Marcas de tiempo"

L["Show timestamps in chat."] = "Mostrar marcas de tiempo en el chat."

L["Class Colors"] = "Colores de clase"

L["Color player names by class."] = "Colorear los nombres de los jugadores según su clase."

L["Short Channel Names"] = "Nombres cortos de canal"

L["Use abbreviated channel names."] = "Usar nombres abreviados de canales."



-- Error Filter

L["Filters"] = "Filtros"

L["Configure which errors to filter."] = "Configurar qué errores filtrar."



-- Frame

L["Move Frames"] = "Mover marcos"

L["Allow moving unit frames."] = "Permitir mover los marcos de unidad."

L["Combat Indicator"] = "Indicador de combate"

L["Show combat indicator on frames."] = "Mostrar el indicador de combate en los marcos."

L["Size"] = "Tamaño"

L["Frame Text"] = "Texto del marco"

L["Show Name"] = "Mostrar nombre"

L["Show Level"] = "Mostrar nivel"

L["Show Class"] = "Mostrar clase"



-- Main Menu Bar

L["Hide Art"] = "Ocultar arte"

L["Hide background art from the main menu bar."] = "Ocultar el arte de fondo de la barra principal."

L["Hide Gryphons"] = "Ocultar grifos"

L["Hide the gryphon decorations."] = "Ocultar las decoraciones de grifos."

L["Show Buttons"] = "Mostrar botones"

L["Configure which buttons to show."] = "Configurar qué botones mostrar."



-- Minimap

L["Shape"] = "Forma"

L["Minimap shape (square or round)."] = "Forma del minimapa (cuadrado o redondo)."

L["Square"] = "Cuadrado"

L["Round"] = "Redondo"

L["Zoom"] = "Zoom"

L["Enable zoom buttons."] = "Activar botones de zoom."



-- Plates Auras

L["Show Buffs"] = "Mostrar beneficios"

L["Display buffs on nameplates."] = "Mostrar beneficios en las placas de nombre."

L["Show Debuffs"] = "Mostrar perjuicios"

L["Display debuffs on nameplates."] = "Mostrar perjuicios en las placas de nombre."

L["Max Icons"] = "Máx. de iconos"

L["Maximum number of icons to display."] = "Número máximo de iconos a mostrar."

L["Only Mine"] = "Solo míos"

L["Only show auras cast by you."] = "Mostrar solo auras lanzadas por ti."

L["Show Duration"] = "Mostrar duración"

L["Display remaining duration on auras."] = "Mostrar la duración restante de las auras."

L["Spell Settings"] = "Ajustes de hechizo"

L["Visibility"] = "Visibilidad"

L["Show this spell on nameplates"] = "Mostrar este hechizo en las placas de nombre. Se incluyen todos los rangos con el mismo nombre."

L["Spell ID All Ranks Desc"] = "ID del hechizo. Los demás rangos con el mismo nombre se recogen automáticamente."

L["Spell Type"] = "Tipo de hechizo"

L["Type"] = "Tipo"

L["Spell Priority"] = "Prioridad del hechizo"

L["Custom Priority"] = "Prioridad personalizada"

L["Priority"] = "Prioridad"

L["Higher priority spells will take precedence regardless of duration"] = "Los hechizos de mayor prioridad tienen preferencia independientemente de la duración"

L["immunities"] = "Inmunidades"

L["cc"] = "Control de masas"

L["silence"] = "Silencios"

L["interrupts"] = "Interrupciones"

L["roots"] = "Raíces"

L["disarm"] = "Desarmes"

L["buffs_defensive"] = "Beneficios defensivos"

L["buffs_offensive"] = "Beneficios ofensivos"

L["buffs_other"] = "Otros beneficios"

L["snare"] = "Ralentizaciones"

L["cast"] = "Hechizos"

L["other"] = "Habilidades del jugador"



-- Tools

L["ESC to OK"] = "ESC como Aceptar"

L["Allow ESC key to confirm dialogs."] = "Permitir que la tecla ESC confirme diálogos."

L["No Combat Errors"] = "Sin errores en combate"

L["Hide errors during combat."] = "Ocultar errores durante el combate."



-- Positions

L["Top"] = "Arriba"

L["Bottom"] = "Abajo"

L["Left"] = "Izquierda"

L["Right"] = "Derecha"

L["Center"] = "Centro"

L["Top Left"] = "Arriba a la izquierda"

L["Top Right"] = "Arriba a la derecha"

L["Bottom Left"] = "Abajo a la izquierda"

L["Bottom Right"] = "Abajo a la derecha"



-- Chat Copying

L["Enable_Chat_Copy_On_Ctrl_Click"] = "Ctrl+Clic en pestaña - |cFFFFD700ventana de copia|r"

L["Enable_Chat_Copy_On_Ctrl_Click_Desc"] = "Activar la copia del chat con Ctrl+Clic en la pestaña del chat"

L["Messages"] = "Mensajes: %d"

L["Drag_to_size"] = "Arrastra para cambiar el tamaño | Clic derecho para cerrar"



-- Tooltip Settings

L["Tooltip_Settings"] = "Ajustes de ventana"

L["Enable_Tooltip_Position"] = "Cambiar posición de la ventana"

L["Enable_Tooltip_Position_Desc"] = "Activar el posicionamiento personalizado de la ventana de descripción emergente"

L["Tooltip_Base_Offset"] = "Desplazamiento base"

L["Tooltip_Base_Offset_Desc"] = "Desplazamiento base de la ventana emergente"

L["Tooltip_Pet_Offset"] = "Desplazamiento de mascota"

L["Tooltip_Pet_Offset_Desc"] = "Desplazamiento adicional de la ventana emergente cuando la mascota está activa"

L["Enable_Chat_Icons"] = "Mostrar iconos en la ventana emergente"

L["Enable_Chat_Icons_Desc"] = "Mostrar iconos de objetos, hechizos y logros en los mensajes del chat"



-- Chat Appearance Settings

L["Enable_Friends_Button_Mod"] = "Ocultar botón de amigos"

L["Enable_Friends_Button_Mod_Desc"] = "Ocultar el botón de amigos en el chat"

L["Enable_Hide_Chat_Frame_Button"] = "Ocultar botón de comunicación"

L["Enable_Hide_Chat_Frame_Button_Tittle"] = "Ocultar botón de comunicación"

L["Enable_Hide_Chat_Frame_Button_Desc"] = "Ocultar el botón de comunicación en el chat"

L["Enable_Hide_Chat_Scroll_Buttons"] = "Ocultar flechas arriba y abajo"

L["Enable_Hide_Chat_Scroll_Buttons_Desc"] = "Ocultar las flechas de desplazamiento arriba y abajo en el chat"

L["Enable_Hide_Chat_Bottom_Button"] = "Ocultar flecha ir al final"

L["Enable_Hide_Chat_Bottom_Button_Desc"] = "Ocultar la flecha de ir al final en el chat"



-- Chat Animations

L["Chat_Animations"] = "Animaciones del chat"

L["Enable_Chat_Animations"] = "Activar animaciones del chat"

L["Enable_Chat_Animations_Desc"] = "Activar animaciones personalizadas del chat"

L["Chat_Tab_Show_Delay"] = "Retraso al mostrar pestañas (seg)"

L["Chat_Tab_Show_Delay_Desc"] = "Retraso antes de mostrar las pestañas del chat"

L["Chat_Tab_Hide_Delay"] = "Retraso al ocultar pestañas (seg)"

L["Chat_Tab_Hide_Delay_Desc"] = "Retraso antes de ocultar las pestañas del chat"

L["Chat_Frame_Fade_Time"] = "Duración de aparición (seg)"

L["Chat_Frame_Fade_Time_Desc"] = "Duración de la animación de aparición del chat"

L["Chat_Frame_Fade_Out_Time"] = "Duración de desaparición (seg)"

L["Chat_Frame_Fade_Out_Time_Desc"] = "Duración de la animación de desaparición del chat"



-- Messages

L["Profile reset to defaults."] = "Perfil restablecido a los valores predeterminados."

L["Module enabled."] = "Módulo activado."

L["Module disabled."] = "Módulo desactivado."



-- Action bar appearance (underscore keys used by options)

L["Hide_Gryphons"] = "Ocultar grifos"

L["Hide_Gryphons_Desc"] = "Ocultar los grifos a los lados de la barra de acción"

L["Hide_ActionBar_Backgrounds"] = "Ocultar fondos de las barras de acción"

L["Hide_ActionBar_Backgrounds_Desc"] = "Ocultar las texturas de fondo de las barras de acción principales"

L["Hide_Secondary_Panels_Backgrounds"] = "Ocultar fondos de formas, mascota y posesión"

L["Hide_Secondary_Panels_Backgrounds_Desc"] = "Ocultar las texturas de fondo de las barras de formas, mascota y posesión"

L["Hide_MaxLevel_Bar"] = "Ocultar barra de nivel máximo"

L["Hide_MaxLevel_Bar_Desc"] = "Ocultar la barra de nivel máximo"

L["Hide_Keyring_Button"] = "Ocultar botón del llavero"

L["Hide_Keyring_Button_Desc"] = "Ocultar el botón del llavero"

L["Hide_Page_Buttons"] = "Ocultar botones de página"

L["Hide_Page_Buttons_Desc"] = "Ocultar los botones de página de la barra (flechas arriba/abajo)"

L["Hide_Page_Numbers"] = "Ocultar números de página por defecto"

L["Hide_Page_Numbers_Desc"] = "Ocultar los números de página de la barra por defecto"

L["Show_Page_Numbers_In_Combat"] = "Mostrar en combate"

L["Show_Page_Numbers_In_Combat_Desc"] = "Mostrar los números de página durante el combate"

L["Show_Page_Numbers_On_Alt"] = "Mostrar con {SUI_MODIFIER}"

L["Show_Page_Numbers_On_Alt_Desc"] = "Mostrar los números de página al mantener {SUI_MODIFIER}"

L["Page_Numbers_Fade_After_Combat"] = "Aparecer/desaparecer suavemente"

L["Page_Numbers_Fade_After_Combat_Desc"] = "Los números de página aparecen al entrar en combate y se ocultan al salir"

L["Page_Numbers_Fade_Time"] = "Duración del fundido"

L["Page_Numbers_Fade_Time_Desc"] = "Duración del fundido de los números de página (segundos)"

L["Button_Border_Alpha"] = "Transparencia del contorno de botones"

L["Button_Border_Alpha_Desc"] = "Transparencia del contorno de los botones de acción"

L["MicroMenu_Alpha"] = "Transparencia de botones del micromenú"

L["MicroMenu_Alpha_Desc"] = "Transparencia de los botones del micromenú (personaje, talentos, etc.)"

L["Bags_Alpha"] = "Transparencia de las bolsas"

L["Bags_Alpha_Desc"] = "Transparencia de los botones de bolsas en la barra de acción"

L["Hide_Reputation_Bar"] = "Ocultar barra de reputación"

L["Hide_Reputation_Bar_Desc"] = "Ocultar la barra de reputación por defecto"

L["Show_Reputation_Bar_On_Alt"] = "Mostrar con {SUI_MODIFIER}"

L["Show_Reputation_Bar_On_Alt_Desc"] = "Mostrar la barra de reputación al mantener {SUI_MODIFIER} (si hay facción seguida)"

L["Hide_Experience_Bar"] = "Ocultar barra de experiencia"

L["Hide_Experience_Bar_Desc"] = "Ocultar la barra de experiencia por defecto"

L["Show_Experience_Bar_On_Alt"] = "Mostrar con {SUI_MODIFIER}"

L["Show_Experience_Bar_On_Alt_Desc"] = "Mostrar la barra de experiencia al mantener {SUI_MODIFIER}"

L["Show_Experience_Bar_On_Gain"] = "Mostrar al ganar experiencia"

L["Show_Experience_Bar_On_Gain_Desc"] = "Mostrar la barra de experiencia al ganar experiencia"

L["Experience_Bar_Fade_Time"] = "Aparecer/desaparecer suavemente"

L["Experience_Bar_Fade_Time_Desc"] = "Duración del fundido de la barra de experiencia (segundos)"

L["Experience_Bar_Show_Time"] = "Tiempo visible"

L["Experience_Bar_Show_Time_Desc"] = "Cuánto tiempo permanece visible la barra de experiencia tras ganar XP (segundos)"

L["Hide_Side_Panels"] = "Ocultar paneles laterales"

L["Hide_Side_Panels_Desc"] = "Ocultar los paneles laterales y mostrarlos al pasar el ratón"

L["Show_Side_Panels_On_Alt"] = "Mostrar con {SUI_MODIFIER}"

L["Show_Side_Panels_On_Alt_Desc"] = "Mostrar los paneles laterales al mantener {SUI_MODIFIER}"



-- Chat option keys

L["Enable_Chat_Hotkeys"] = "Activar teclas rápidas de chat"

L["Hotkey_Yell"] = "|cFFFFD700Ctrl+Shift+Enter|r: Gritar"

L["Hotkey_Say"] = "|cFFFFD700Shift+Enter|r: Hablar"

L["Hotkey_Auto"] = "|cFFFFD700Ctrl+Enter|r: Auto"

L["Chat_Wheel"] = "Rueda del chat"

L["Enable_Chat_Bar"] = "Activar la barra de chat |cFFFFD700ChatBar|r"

L["Show_Chat_Bar_On_Alt"] = "Ocultar y mostrar al mantener {SUI_MODIFIER}"

L["Chat_Shortening"] = "Canales"

L["Enable_Channel_Shortening"] = "Activar abreviaturas de canales"

L["Chat_Appearance"] = "Apariencia"



-- Extensiones nativas

L["Extensions_Title"] = "Extensiones"

L["PA_Title"] = "Seguimiento de reutilizaciones"

L["PA_Description"] = "Sigue habilidades del grupo a partir de lanzamientos observados."

L["PA_General"] = "General"

L["PA_ShowPlayer"] = "Mostrar en el jugador"

L["PA_Content"] = "Mostrar"

L["PA_AllAbilities"] = "Todas las habilidades"

L["PA_CooldownAbilities"] = "Solo en reutilización"

L["PA_CooldownOrActiveAbilities"] = "Solo en reutilización o mientras está activa"

L["PA_Contexts"] = "Dónde mostrar"

L["PA_Position"] = "Posición y visualización"

L["PA_CooldownEdge"] = "Mostrar borde de reutilización circular"

L["PA_Blizzard"] = "Aspecto predeterminado"

L["PA_Compact"] = "Marcos compactos"

L["PA_Side"] = "Lado de anclaje"

L["PA_Growth"] = "Dirección de crecimiento"

L["PA_Left"] = "Izquierda"

L["PA_Right"] = "Derecha"

L["PA_Up"] = "Arriba"

L["PA_Down"] = "Abajo"

L["PA_OffsetX"] = "Desplazamiento X"

L["PA_OffsetY"] = "Desplazamiento Y"

L["PA_AdaptiveTwoRows"] = "Dos filas adaptables"
L["PA_AdaptiveTwoRowsDesc"] = "Rellena cada columna de arriba abajo. Los iconos impares van en la fila superior y los pares en la inferior."
L["PA_Size"] = "Tamaño de icono"

L["PA_Spacing"] = "Espaciado"

L["PA_PerRow"] = "Iconos por fila"

L["PA_Spells"] = "Configuración de hechizos"

L["PA_AddSpell"] = "Añadir hechizo"

L["PA_ConfigureSpells"] = "Configurar hechizos"

L["PA_SpellID"] = "ID de hechizo"

L["PA_Class"] = "Clase"

L["PA_Other"] = "Otros"

L["PA_Default"] = "Restablecer"

L["PA_ResetConfirm"] = "¿Restaurar la lista de hechizos por defecto? Los hechizos añadidos se eliminarán."

L["PA_Add"] = "Añadir"

L["PA_InvalidID"] = "ID de hechizo no válido."

L["PA_SelectSpell"] = "Elegir hechizo"

L["PA_Remove"] = "Eliminar"

L["PA_SpellEnabled"] = "Seguir"

L["PA_Cooldown"] = "Reutilización (s)"

L["PA_Order"] = "Orden"

L["PA_Show"] = "Condición de visualización"

L["PA_IconSize"] = "Tamaño de este icono"

L["PA_Text"] = "Texto de reutilización"

L["PA_Glow"] = "Resplandor"

L["PA_GlowType"] = "Tipo de resplandor"

L["PA_GlowWhen"] = "Resplandor cuando"

L["PA_GlowColor"] = "Color de resplandor"

L["PA_GlowLines"] = "Líneas de resplandor"

L["PA_GlowSpeed"] = "Velocidad del resplandor"

L["PA_GlowLength"] = "Longitud"

L["PA_GlowThickness"] = "Grosor"

L["PA_GlowOffsetX"] = "Desplazamiento X"

L["PA_GlowOffsetY"] = "Desplazamiento Y"

L["PA_GlowScale"] = "Escala"

L["PA_GlowBorder"] = "Línea de borde"

L["PA_UseGlowColor"] = "Usar color propio"

L["PA_WhileActive"] = "Mientras está activo"

L["PA_Border"] = "Borde"

L["PA_Pixel"] = "Píxel"

L["PA_AutoCast"] = "Lanzamiento automático"

L["PA_ButtonGlow"] = "Resplandor de botón"

L["PA_Always"] = "Siempre"

L["PA_OnlyCooldown"] = "En reutilización"

L["PA_OnlyReady"] = "Listo"

L["PA_Arena"] = "Arena"

L["PA_Party"] = "Grupo"

L["PA_Raid"] = "Banda"



SarychUI.RegisterLocale("esES", L)

end



do

-- UI string map: Russian source -> esES

local M = {}

M["ui.unit_frames.show_blizzard_text"] = "Ajustes originales de Blizzard"

M["ui.cc.addon_management"] = "Gestión de addons"

M["ui.cc.timer_limit_enabled"] = "Limitar temporizadores"

M["ui.cc.timer_limit"] = "Límite del temporizador (segundos)"

M["ui.cc.addon_timers"] = "Temporizadores en otros addons"

M["ui.cc.addon_timers_desc"] = "Mostrar los números de reutilización de SarychUI en los elementos de este addon. Este interruptor no activa ni desactiva el propio addon."

M["ui.cc.addon_timers_empty"] = "No se encontraron addons de terceros."

M["ui.unit_frames.hide_text"] = "Estilo SarychUI"

M["ui.unit_frames.bfa_text"] = "Ajustes originales de Blizzard BFA"

M["ui.unit_frames.thousands_separator"] = "Separador de miles"

M["ui.unit_frames.thousands_separator_desc"] = "Mostrar los valores completos de salud y recursos con comas entre los miles: 1234567 → 1,234,567. Solo para el estilo BFA."

M["ui.unit_frames.status_text_size"] = "Tamaño del texto de las barras"

M["ui.unit_frames.status_text_scale"] = "Escala del texto"

M["ui.unit_frames.status_text_scale_desc"] = "Tamaño del texto de salud y recursos en las barras. 100% es el tamaño original de Blizzard. Se aplica a todos los modos de indicadores de texto."

M["+ Текст боя"] = "+ Texto de combate"

M["ui.options_077ad54da2"] = "Seguimiento de reutilización de habilidades"

M["- Текст боя"] = "- Texto de combate"

M["/аыефсл"] = "/fstack"

M["/гильдия"] = "/guild"

M["/группа"] = "/party"

M["/крик"] = "/yell"

M["/кудщфв"] = "/reload"

M["/рейд"] = "/raid"

M["/сдуфк"] = "/clear"

M["/сказать"] = "/say"

M["/эмоция"] = "/emote"

M["ui.0_right_90_top_180_left_270_bottom_you_can_also__ca8d4c86"] = "0 = derecha, 90 = arriba, 180 = izquierda, 270 = abajo. Tambien puede arrastrar el boton en el minimapa."

M["1-10 мин"] = "1 a 10 minutos"

M["< 60 сек"] = "< 60 segundos"

M["< Текст боя"] = "< Texto de combate"

M["> 10 мин"] = "> 10 minutos"

M["API обнаружен"] = "API detectada"

M["ui.ctrl_left_click_a_tab_cffffd700copy_window_r_c5fa7205"] = "Ctrl + Left-Click una pestaña - |cFFFFD700copiar ventana|r"

M["SarychUI Bags управляет банком"] = "SarychUI Bags controla el banco"

M["Baud Bag управляет банком"] = "Baud Bag controla el banco"

M["Режим сумок: классические, ElvUI или Baud Bag"] = "Modo bolsas: clásico, ElvUI o Baud Bag"

M["Классические сумки WoW, объединённая ElvUI-сумка или Baud Bag. Требуется /reload."] = "Bolsas WoW clásicas, bolsa ElvUI combinada o Baud Bag. Requiere /reload."

M["Открыть настройки Baud Bag."] = "Abrir ajustes de Baud Bag."

M["Открыть настройки Baud Bag"] = "Abrir ajustes de Baud Bag"

M["Настройки Baud Bag"] = "Ajustes de Baud Bag"

M["Поле поиска на окне основной сумки Baud Bag (слева от кнопки сортировки)"] = "Campo de búsqueda en la ventana principal de Baud Bag (izquierda del botón de ordenar)"

M["Кнопка на окне основной сумки Baud Bag"] = "Botón en la ventana principal de Baud Bag"

M["Сортировать сумки"] = "Ordenar bolsas"

M["ElvUI сумка"] = "Bolsa ElvUI"

M["ID заклинания"] = "ID de hechizo"

M["ui.pvp_icons_bc0c1b5c"] = "Iconos JcJ"

M["ui.pvp_timer_e22f7336"] = "Temporizador JcJ"

M["ui.sarychui_sets_the_angle_you_can_also_drag_the_bu_91caec5f"] = "SarychUI establece el angulo; tambien puede arrastrar el boton en el minimapa"

M["ui.shift_left_click_cffffd700set_raid_target_r_cd8707b9"] = "Mayús + Left-Click |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t - |cFFFFD700Establecer objetivo de incursión|r"

M["ui.shift_left_click_an_emblem_at_a_vendor_quantity__4f65d66d"] = "Shift+Left-Click un emblema en un proveedor - ventana de cantidad. Compra 1 por cuadro (sin congelar)."

M["ui.slash_command_after_the_text_for_example_dance_o_c8e8b347"] = "Comando de barra diagonal después del texto, p. /dance"

M["ui.tinterface_common_voicechat_speaker_14_14_0_0_t__b1baf0f3"] = "|TInterface\\COMMON\\VOICECHAT-SPEAKER:14:14:0:0|t Sonido en excepciones"

M["|TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t Применить быстрые настройки оригинального интерфейса"] = "|TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t Aplicar configuración rápida para la interfaz de usuario predeterminada"

M["ui.tinterface_cursor_directions_14_14_0_0_t_achieve_e70d1ba9"] = "|TInterface\\CURSOR\\Directions:14:14:0:0|t Capturas de pantalla automáticas de logros"

M["ui.tinterface_cursor_pvp_15_3_15_3_0_0_t_release_sp_59cc5fcf"] = "|TInterface\\CURSOR\\PVP:15.3:15.3:0:0|t Liberar espíritu en PVP"

M["ui.tinterface_cursor_repairnpc_15_3_15_3_0_0_t_equi_da1fe9fe"] = "|TInterface\\CURSOR\\REPAIRNPC:15.3:15.3:0:0|t Reparación de equipos"

M["ui.tinterface_characterframe_ui_stateicon_22_22_0_0_39d775be"] = "|TInterface\\CharacterFrame\\UI-StateIcon:26:26:0:0:256:128:128:256:0:61|t Habilitar"

M["ui.tinterface_gossipframe_availablequesticon_14_14__52f6f76c"] = "|TInterface\\GossipFrame\\AvailableQuestIcon:14:14:0:0|t Automatización de misiones"

M["ui.tinterface_gossipframe_trainergossipicon_14_14_0_4984ef1b"] = "|TInterface\\GossipFrame\\TrainerGossipIcon:14:14:0:0|t Autoaprendizaje de todas las habilidades"

M["ui.tinterface_icons_spell_holy_summonchampion_14_14_bc0f8a6c"] = "|TInterface\\Icons\\Spell_Holy_SummonChampion:14:14:0:0|t Compra fácil de emblemas"

M["ui.tinterface_minimap_tracking_flightmaster_17_17_0_0e210569"] = "|TInterface\\Minimap\\Tracking\\FlightMaster:17:17:0:0|t Horarios de vuelo"

M["|TInterface\\PVPFrame\\PVP-ArenaPoints-Icon:15.4:15.4:0:0|t Показать ожидаемое количество очков арены"] = "|TInterface\\PVPFrame\\PVP-ArenaPoints-Icon:15.4:15.4:0:0|t Mostrar puntos de arena esperados"

M["|cFFFFD700Пометка:|r "] = "|cFFFFD700Consejo:|r"

M["ui.cffffd700tip_r_hold_the_keybind_to_open_the_whee_f059017d"] = "|cFFFFD700Consejo:|r Mantenga presionada la combinación de teclas para abrir la rueda. Suelte para cerrar."

M["|cFFFFD700Пометка:|r Улучшает качество событий неймплейтов, повышает производительность и точность отображения арены."] = "|cFFFFD700Consejo:|r Mejora la calidad, el rendimiento y la precisión de visualización de la arena del evento de placa de identificación."

M["|cFFFFD700Пометка:|r Улучшает качество событий неймплейтов, повышает производительность и точность отображения аур."] = "|cFFFFD700Consejo:|r Mejora la calidad del evento de la placa de identificación, el rendimiento y la precisión de la visualización del aura."

M["ui.cffffd700warlock_r_always_show_until_threshold_a0663dd5"] = "|cFFFFD700Warlock|r: mostrar siempre hasta el umbral (%)"

M["|cff1A9919Зеленый|r"] = "|cff1A9919Verde|r"

M["|cff4A90E2Синий|r"] = "|cff4A90E2Azul|r"

M["|cff808080Когда индикатор ElvUI становится больше или меньше (например, цель ближе/дальше), иконки аур тоже чуть меняют размер.|r"] = "|cff808080Cuando la placa de identificación ElvUI aumenta o disminuye (por ejemplo, objetivo más cercano/farther), los iconos de aura también aumentan ligeramente.|r"

M["|cff9900FFФиолетовый|r"] = "|cff9900FFMorado|r"

M["|cffFFD700Золотой|r"] = "|cffFFD700Dorado|r"

M["ui.cffff4444awesomewotlk_not_detected_r_cff808080st_3db2ae3e"] = "|cffff4444AwesomeWotlk no detectado.|r |cff808080Estado: Sistema.|r"

M["Автор:"] = "Autor:"

M["ui.automation_ef3f5a55"] = "Automatización"

M["ui.quest_automation_9b8e89fc"] = "Automatización de misiones"

M["ui.auto_learn_all_abilities_5e664afa"] = "Autoaprende todas las habilidades"

M["ui.auto_sell_junk_at_vendors_89f0188e"] = "Venta automática de basura a vendedores"

M["ui.achievement_auto_screenshots_5e9d2343"] = "Capturas de pantalla automáticas de logros"

M["Адаптивно"] = "Adaptativo"

M["Аддоны"] = "AddOns"

M["Активные фильтры"] = "Filtros activos"

M["ui.chat_animations_d31a304f"] = "animaciones de chat"

M["ui.anti_spam_window_1dbac502"] = "Ventana antispam"

M["ui.arena_cada76b8"] = "Arena"

M["Атиеш"] = "Atiesh"

M["Ауры"] = "Auras"

M["Ауры на индикаторах здоровья"] = "Auras de placas de nombre"

M["Ауры персонажа"] = "Auras de personajes"

M["Ауры фреймов"] = "Auras de marcos"

M["ui.base_tooltip_window_y_offset_e3188c0c"] = "Desplazamiento Y de la ventana de información sobre herramientas base"

M["ui.base_y_offset_2476b6cb"] = "Desplazamiento base Y"

M["ui.target_and_focus_buffs_and_debuffs_grow_upward_f_060bb2a1"] = "Los beneficios y perjuicios del objetivo y el foco crecen hacia arriba desde el marco."

M["Без границы"] = "Sin borde"

M["Битва начнется"] = "La batalla comenzará"

M["Блок валюты"] = "bloque de moneda"

M["ui.side_panels_d0eaeda0"] = "Paneles laterales"

M["ui.large_icons_centered_5e26f3ff"] = "Iconos grandes centrados"

M["Быстрая покупка"] = "Compra rápida"

M["ui.fast_scroll_293951b5"] = "Desplazamiento rápido"

M["ui.quick_actions_29fa2be4"] = "Acciones rápidas"

M["Быстрые настройки Blizzard"] = "Blizzard configuración rápida"

M["ui.quick_status_report_to_chat_hold_cffffd700alt_r__337ba482"] = "Informe de estado rápido para chatear: mantén presionado |cFFFFD700Alt|r y haz clic izquierdo en una habilidad, HP/MP barra o aura, lo cual es útil para informarle al grupo sobre la preparación, los recursos o los efectos."

M["Вал'анир"] = "Val'anyr"

M["Введите имя и нажмите «Сохранить»: текущие настройки скопируются в этот профиль, и он сразу станет активным."] = "Ingrese un nombre y presione Guardar: la configuración actual se copia en este perfil y se activa inmediatamente."

M["Введите текст для фильтрации"] = "Introduce texto para filtrar"

M["ui.vertical_position_769cbe51"] = "posición vertical"

M["ui.cast_icon_vertical_position_5dde7a79"] = "Posición vertical del icono de transmisión"

M["ui.other_icon_vertical_position_ab3f910a"] = "Otro icono en posición vertical"

M["ui.vertical_position_of_right_side_icons_mobility_o_bc6051af"] = "Posición vertical de los iconos del lado derecho (movilidad/other) en relación con la placa de identificación"

M["ui.vertical_position_of_center_icons_control_cast_c53c2af4"] = "Posición vertical de los iconos centrales (control, reparto)"

M["ui.vertical_offset_7c6782fb"] = "Desplazamiento vertical"

M["ui.vertical_offset_of_auras_from_the_top_of_the_fra_67c8c00e"] = "Desplazamiento vertical de las auras respecto al borde superior del marco."

M["ui.vertical_offset_of_the_extra_exceptions_frame_331992de"] = "Desplazamiento vertical del marco de excepciones adicionales"

M["ui.player_combat_indicator_vertical_offset_f6498e5b"] = "Desplazamiento vertical del indicador de combate del jugador"

M["ui.focus_combat_indicator_vertical_offset_4e683b56"] = "Desplazamiento vertical del indicador de combate de enfoque"

M["ui.target_combat_indicator_vertical_offset_f3e679de"] = "Desplazamiento vertical del indicador de combate objetivo"

M["ui.vertical_offset_of_player_abilities_relative_to__c2b512f7"] = "Desplazamiento vertical de las habilidades del jugador en relación con los íconos centrales"

M["ui.incoming_damage_text_vertical_offset_20cdd40b"] = "Desplazamiento vertical del texto de daño entrante"

M["ui.healing_text_vertical_offset_2e15e1d8"] = "Desplazamiento vertical del texto corrector"

M["ui.damage_text_vertical_offset_31b05d57"] = "Desplazamiento vertical del texto dañado"

M["Вертикальное смещение фрейма баффов (относительно правого верхнего угла)"] = "Desplazamiento vertical del marco de mejora (desde la esquina superior derecha)"

M["ui.player_frame_vertical_offset_3b0c8bb6"] = "Desplazamiento vertical del marco del jugador"

M["ui.system_message_frame_vertical_offset_ef03980e"] = "Desplazamiento vertical del marco de mensaje del sistema"

M["ui.boss_message_frame_vertical_offset_769b45ba"] = "Desplazamiento vertical del marco de mensaje del jefe"

M["ui.focus_frame_vertical_offset_28c9aa48"] = "Desplazamiento vertical del cuadro de enfoque"

M["ui.target_frame_vertical_offset_49088333"] = "Desplazamiento vertical del marco de destino"

M["ui.focus_an_arena_frame_with_cffffd700right_click_r_474592ee"] = "Enfoca un marco de arena con |cFFFFD700Right-Click|r"

M["ui.focus_with_modifier_left_click_d02a9468"] = "Enfoque con Modificador + Left-Click"

M["ui.minimap_element_visibility_7d4ad6d8"] = "Visibilidad del elemento del minimapa"

M["ui.visual_improvements_dbe067b7"] = "Mejoras visuales"

M["ui.enables_a_dota_style_chat_wheel_hold_the_bound_k_72ec1976"] = "Habilita una rueda de chat estilo Dota: mantenga presionada la tecla enlazada para abrir la rueda de frases."

M["ui.enables_system_error_interception_hide_exception_a533c002"] = "Habilita la interceptación de errores del sistema: ocultar listas/exception, tiempos y un marco adicional. Sin esto, otras configuraciones de filtro no hacen nada."

M["ui.enable_a54eaf37"] = "Activar"

M["Включить VIP команды в контекстном меню чата"] = "Habilite los comandos VIP en el menú contextual del chat"

M["ui.enable_focuser_dec5df90"] = "Habilitar enfocador"

M["ui.enable_quest_automation_d958c908"] = "Habilitar la automatización de misiones"

M["ui.enable_automatic_chat_text_fade_out_d1d0f30b"] = "Habilitar la desaparición automática del texto del chat"

M["ui.enable_auto_learning_all_available_trainer_abili_c6d03eed"] = "Habilite el aprendizaje automático de todas las habilidades de entrenador disponibles mientras mantiene presionada una tecla modificadora"

M["ui.enable_hotkey_for_automatic_channel_selection_pa_040bae88"] = "Habilite la tecla de acceso rápido para la selección automática de canales (party/raid/battleground/arena)"

M["ui.enable_hotkey_for_yell_chat_7cad0170"] = "Habilitar tecla de acceso rápido para chatear con gritos"

M["ui.enable_hotkey_for_say_chat_8ec72e86"] = "Habilitar tecla de acceso rápido para decir chat"

M["ui.enable_extra_frame_7d3ac481"] = "Habilitar marco adicional"

M["Включить изменение позиции и масштаба фрейма баффов персонажа"] = "Habilitar cambios de escala y posición del marco de mejora de personajes"

M["ui.enable_minimap_position_changes_4c605c35"] = "Habilitar cambios de posición en el minimapa"

M["ui.enable_icons_in_the_tooltip_window_93f56a27"] = "Habilitar iconos en la ventana de información sobre herramientas"

M["ui.enable_or_disable_all_chat_hotkeys_fef695d7"] = "Activar o desactivar todas las teclas de acceso rápido del chat"

M["ui.enable_or_disable_the_module_ce99024f"] = "Activar o desactivar el módulo"

M["ui.enable_or_disable_the_chat_panel_6231f59e"] = "Activar o desactivar el panel de chat"

M["ui.enable_chat_fade_out_f1a4afbf"] = "Habilitar la desaparición gradual del chat"

M["ui.enable_chat_wheel_2bf2f8fd"] = "Habilitar rueda de chat"

M["ui.enable_chat_copy_via_ctrl_left_click_on_a_chat_t_be335f9e"] = "Habilite la copia del chat mediante Ctrl + Left-Click en una pestaña de chat"

M["ui.enable_module_b623b573"] = "Activar módulo"

M["ui.enable_combat_text_processing_healing_and_damage_68021d30"] = "Habilitar el procesamiento de textos de combate (curación y daño)"

M["ui.enable_damage_text_processing_lines_starting_wit_6c02198e"] = "Habilitar el procesamiento de texto dañado (líneas que comienzan con <)"

M["Включить отображение иконок расовых способностей"] = "Habilitar íconos de habilidades raciales"

M["Включить отображение иконок тринкетов"] = "Habilitar íconos de baratijas"

M["ui.enable_timers_on_cast_bars_fbf818d1"] = "Habilitar temporizadores en barras de reparto"

M["ui.castbar_tick_marks"] = "Marcas de pulsos de hechizos"

M["ui.show_castbar_tick_marks"] = "Mostrar marcas de pulsos"

M["ui.vertical_tick_marks_on_channeled_spells_same_ide_1110cd00"] = "Marcas verticales de ticks en hechizos canalizados (como en Gnosis)."

M["ui.show_ticks_on_player_target_and_focus_channeled__134fb19e"] = "Mostrar ticks en las canalizaciones del jugador, el objetivo y el foco."

M["ui.ticks_on_the_player_cast_bar_f635e56e"] = "Ticks en la barra del jugador"

M["ui.ticks_on_the_target_cast_bar_bb2f0d31"] = "Ticks en la barra del objetivo"

M["ui.ticks_on_the_focus_cast_bar_988f412a"] = "Ticks en la barra del foco"

M["ui.tick_color_65da6335"] = "Color de los ticks"

M["ui.color_of_the_vertical_tick_marks_on_the_channel__4b22d224"] = "Color de las marcas verticales en la barra de canalización."

M["ui.thickness_3c149a80"] = "Grosor"

M["ui.width_of_each_vertical_tick_mark_2725e403"] = "Ancho de cada marca vertical."

M["ui.enable_awesomewotlk_support_682ef994"] = "Habilitar soporte AwesomeWotlk"

M["ui.enable_transparency_33d8cb9a"] = "Habilitar transparencia"

M["Включить прозрачность от дистанции"] = "Habilitar la transparencia basada en la distancia"

M["Включить расовую способность"] = "Habilitar habilidad racial"

M["ui.enable_hiding_00e7e1b5"] = "Habilitar ocultación"

M["ui.enable_incoming_damage_text_offset_lines_startin_f4c0bc6b"] = "Habilitar desplazamiento de texto de daño entrante (líneas que comienzan con -)"

M["ui.enable_healing_text_offset_lines_starting_with_6ea6fad1"] = "Habilitar desplazamiento de texto reparador (líneas que comienzan con +)"

M["ui.enable_bag_sorting_c5d4fbe4"] = "Habilitar clasificación de bolsas"

M["ui.enable_search_bar_7567b8b3"] = "Habilitar barra de búsqueda"

M["Включить тринкеты"] = "Habilitar baratijas"

M["ui.enable_tooltip_at_cursor_02992a7b"] = "Habilitar información sobre herramientas en el cursor"

M["ui.enable_class_color_mentions_8f666276"] = "Activar menciones con color de clase"

M["Включить фильтр"] = "Habilitar filtro"

M["Включить фильтрацию сообщений в чате"] = "Habilitar el filtrado de mensajes de chat"

M["ui.enable_emoji_fc883107"] = "Habilitar emojis"

M["Включить/выключить "] = "Activar/Desactivar "

M["ui.appearance_c407960b"] = "Apariencia"

M["Внешний курсор"] = "Cursor exterior"

M["Воин"] = "Guerrero"

M["ui.play_a_sound_when_exceptions_appear_f5a4550e"] = "Reproducir un sonido cuando aparecen excepciones."

M["Восстановить фильтры по умолчанию"] = "Restaurar filtros predeterminados"

M["ui.temporary_window_to_prevent_repeated_identical_m_0b74dd94"] = "Ventana temporal para evitar que se repitan mensajes idénticos (segundos)"

M["ui.animation_time_a171576d"] = "tiempo de animación"

M["ui.animation_time_sec_c17fb702"] = "Tiempo de animación (seg)"

M["ui.visibility_time_7728fd5f"] = "tiempo de visibilidad"

M["ui.how_long_a_message_stays_visible_before_fading_s_426eb11a"] = "Cuánto tiempo permanece visible un mensaje antes de desaparecer (segundos)"

M["ui.fade_in_out_time_for_text_indicators_seconds_61038a21"] = "Tiempo de aparición gradual/out para indicadores de texto (segundos)"

M["ui.how_long_chat_messages_stay_visible_seconds_37bc27b4"] = "Cuánto tiempo permanecen visibles los mensajes de chat (segundos)"

M["ui.floating_combat_text_98aee2fe"] = "Texto de combate flotante"

M["Вспышка света"] = "Destello de Luz"

M["ui.incoming_damage_healing_proc_text_364880e4"] = "Entrante: daño, curación, texto de activación"

M["Вы должны подождать;Нет места."] = "Debes esperar; el inventario está lleno."

M["ui.choose_a_modifier_key_for_focuser_f227e70c"] = "Elija una tecla modificadora para Focuser"

M["ui.choose_a_modifier_key_for_quest_automation_20d70ca5"] = "Elija una tecla modificadora para la automatización de misiones"

M["ui.choose_a_modifier_key_for_auto_learning_held_whi_0ff5cc2d"] = "Elija una tecla modificadora para el aprendizaje automático (mantenida mientras la ventana del entrenador está abierta)"

M["ui.choose_a_modifier_key_for_repair_a4e4cc9e"] = "Elija una tecla modificadora para reparar"

M["ui.choose_a_mouse_button_for_moving_windows_e71188c8"] = "Elija un botón del mouse para mover ventanas"

M["Выберите профиль"] = "Seleccionar perfil"

M["Выбрать профиль"] = "Elegir perfil"

M["ui.highlights_dispellable_buffs_on_target_and_focus_e18eea88"] = "Destaca las ventajas disipables en el objetivo y el enfoque (efectos mágicos)"

M["ui.disabling_the_module_switches_indicators_to_clas_6bccb1d6"] = "Deshabilitar el módulo cambia los indicadores al WoW clásico y requiere una recarga."

M["ui.icon_height_7784ef6f"] = "Altura del icono"

M["ui.player_ability_rectangular_icon_height_211f6c2e"] = "Altura del icono rectangular de habilidad del jugador"

M["ui.horizontal_position_61d6f187"] = "posición horizontal"

M["ui.cast_icon_horizontal_position_right_of_control_6718062b"] = "Posición horizontal del icono de transmisión (derecha del control)"

M["ui.other_icon_horizontal_position_right_of_mobility_d9a92a09"] = "Otro icono posición horizontal (derecho de movilidad)"

M["Горизонтальная позиция иконок справа (mobility/other) от неймплейта"] = "Posición horizontal de los iconos del lado derecho (movilidad/other) en relación con la placa de identificación"

M["ui.player_combat_indicator_horizontal_offset_b8b4902e"] = "Desplazamiento horizontal del indicador de combate del jugador"

M["ui.focus_combat_indicator_horizontal_offset_725ca9be"] = "Desplazamiento horizontal del indicador de combate de enfoque"

M["ui.target_combat_indicator_horizontal_offset_4f3c79b8"] = "Desplazamiento horizontal del indicador de combate objetivo"

M["ui.incoming_damage_text_horizontal_offset_ab4c9d31"] = "Desplazamiento horizontal del texto de daño entrante"

M["ui.healing_text_horizontal_offset_0a6cec43"] = "Desplazamiento horizontal del texto corrector"

M["ui.damage_text_horizontal_offset_57302fae"] = "Desplazamiento horizontal del texto dañado"

M["Горизонтальное смещение фрейма баффов (относительно правого верхнего угла)"] = "Desplazamiento horizontal del marco de mejora (desde la esquina superior derecha)"

M["ui.player_frame_horizontal_offset_3f787562"] = "Desplazamiento horizontal del marco del jugador"

M["ui.focus_frame_horizontal_offset_e352e819"] = "Desplazamiento horizontal del cuadro de enfoque"

M["ui.target_frame_horizontal_offset_b338c1be"] = "Desplazamiento horizontal del marco de destino"

M["ui.hotkeys_13b0a5cc"] = "Teclas rápidas"

M["ui.border_6eeed8a0"] = "Borde"

M["ui.griffons_5a1491cb"] = "Grifos"

M["Громовая ярость"] = "Thunderfury"

M["Громовой утёс"] = "Cima del Trueno"

M["Даларан"] = "Dalaran"

M["Дарнасс"] = "Darnassus"

M["Делает арена фреймы полупрозрачными (50%), когда противник дальше 40 ярдов.\\n\\nРаботает только с AwesomeWotlk."] = "Hace que los marcos de la arena sean semitransparentes (50%) cuando el enemigo está a más de 40 yardas.\\n\\nRequiere AwesomeWotlk."

M["ui.makes_blizzard_windows_movable_drag_to_move_cont_4272ff82"] = "Hace que las ventanas Blizzard sean móviles. Arrastre para mover, Control+Mouse Wheel para escalar, Control+Click para alternar la posición guardada."

M["Деньги"] = "Dinero"

M["ui.message_fade_out_animation_duration_seconds_41f1cace"] = "Duración de la animación de desaparición gradual del mensaje (segundos)"

M["ui.chat_fade_out_animation_duration_66f69bc3"] = "Duración de la animación de desaparición gradual del chat"

M["ui.chat_fade_out_animation_duration_sec_f2bee419"] = "Duración de la animación de desaparición gradual del chat (seg.)"

M["ui.chat_fade_in_animation_duration_a76e4b0f"] = "Duración de la animación de aparición gradual del chat"

M["ui.chat_fade_in_animation_duration_sec_e068c480"] = "Duración de la animación de aparición gradual del chat (seg.)"

M["ui.for_cffffd700warlocks_r_always_show_cffffd700tar_a08386de"] = "Para |cFFFFD700Warlocks|r, siempre muestra el porcentaje de salud |cFFFFD700objetivo|r mientras la salud esté por encima del umbral establecido"

M["Для применения режима сумок требуется перезагрузка интерфейса."] = "La aplicación del modo bolsa requiere una recarga de la interfaz de usuario."

M["ui.until_doors_open_8746f383"] = "Tiempo hasta la apertura"

M["Добавить"] = "Añadir"

M["Добавить в список скрытия"] = "Agregar a la lista oculta"

M["ui.add_spell_7324ee9c"] = "Agregar hechizo"

M["ui.add_exception_c41bd283"] = "Agregar excepción"

M["ui.add_exception_item_id_3880a256"] = "Agregar excepción (ID de artículo)"

M["Добавить фильтр"] = "Agregar filtro"

M["ui.adds_a_font_size_menu_6_20_to_the_chat_tab_menu_a7d6e22c"] = "Agrega un menú de tamaño de fuente (6-20) al menú de la pestaña de chat."

M["ui.loot_903cc320"] = "Botín"

M["ui.fraction_of_nameplate_height_added_to_the_vertic_2b5550e2"] = "Fracción de la altura de la placa de identificación agregada al desplazamiento vertical de los íconos del lado derecho. Sólo si los \"Iconos del lado derecho\" están habilitados."

M["ui.fraction_of_nameplate_height_added_to_the_vertic_4513528e"] = "Fracción de la altura de la placa de identificación agregada al desplazamiento vertical de los íconos centrales. Sólo si está habilitado \"Iconos grandes centrados\"."

M["Доля высоты якоря, добавляемая к вертикальному смещению иконок игрока. Работает только если включено «Способности игрока»."] = "Fracción de la altura del ancla agregada al desplazamiento vertical de los íconos del jugador. Sólo si las \"Habilidades del jugador\" están habilitadas."

M["ui.fraction_of_nameplate_width_added_to_the_horizon_37b4234a"] = "Fracción del ancho de la placa de identificación agregada al desplazamiento horizontal de los íconos del lado derecho. Sólo si los \"Iconos del lado derecho\" están habilitados."

M["ui.fraction_of_nameplate_width_added_to_the_horizon_81c4438e"] = "Fracción del ancho de la placa de identificación agregada al desplazamiento horizontal de los íconos centrales. Sólo si está habilitado \"Iconos grandes centrados\"."

M["Доля ширины якоря, добавляемая к горизонтальному смещению иконок игрока. Работает только если включено «Способности игрока»."] = "Fracción del ancho del ancla agregada al desplazamiento horizontal de los íconos del jugador. Sólo si las \"Habilidades del jugador\" están habilitadas."

M["ui.extra_d51dd676"] = "Extra"

M["ui.further_shift_player_ability_icons_based_on_name_cd15cf79"] = "Cambie aún más los íconos de habilidades del jugador según el tamaño de la placa de identificación."

M["ui.further_shift_right_side_icons_based_on_nameplat_36c6039f"] = "Cambie aún más los iconos del lado derecho según el tamaño de la placa de identificación."

M["ui.further_shift_center_icons_based_on_nameplate_si_82a6a3fb"] = "Más iconos del centro de cambios según el tamaño de la placa de identificación."

M["ui.extra_fps_indicator_vertical_offset_from_the_bas_0d065096"] = "Desplazamiento vertical adicional del indicador FPS desde la posición base"

M["ui.extra_fps_indicator_horizontal_offset_from_the_b_b82e5264"] = "Desplazamiento horizontal adicional del indicador FPS desde la posición base"

M["ui.extra_indicator_offset_for_rogue_vs_normal_mobs__8f6def7f"] = "Desplazamiento de indicador adicional para mobs Rogue vs normales (píxeles)"

M["ui.extra_indicator_offset_for_elite_rare_and_boss_u_1aa497f3"] = "Compensación de indicador adicional para unidades de élite, raras y jefes (píxeles)"

M["ui.extra_tooltip_y_offset_when_the_pet_action_bar_i_f25b3718"] = "Desplazamiento Y de información sobre herramientas adicional cuando la barra de acción de la mascota está visible"

M["Дополнительное смещение поверх базовой позиции по кругу (phraseDistance + угол)."] = "Desplazamiento adicional en la parte superior de la posición circular base (fraseDistance + ángulo)."

M["ui.extra_chat_features_86a7ccac"] = "Funciones de chat adicionales"

M["Дополнительный отступ курсора от края слайсов, чтобы не терять фокус сектора."] = "Relleno adicional del cursor desde los bordes de corte para que no se pierda el foco del sector."

M["ui.extra_error_frame_5571a4e3"] = "Marco de error adicional"

M["Достижение"] = "Logro"

M["Доступно только при обнаруженном AwesomeWotlk (Система)."] = "Solo disponible cuando se detecta AwesomeWotlk (Sistema)."

M["ui.other_001f75c6"] = "Otro"

M["ui.echo_exception_text_to_chat_1698f29c"] = "Texto de excepción de eco para chatear"

M["ui.if_you_close_the_bottom_loot_roll_window_the_oth_68ed5d00"] = "Si cierras la ventana de botín inferior, los demás se mueven hacia abajo en lugar de flotar en el aire."

M["ui.if_checked_completed_quests_are_turned_in_automa_5f531398"] = "Si está marcado, las misiones completadas se entregarán automáticamente|n|n¡Las misiones que requieren que pagues oro no se entregarán automáticamente!"

M["ui.if_checked_available_quests_are_accepted_automat_bcf045d7"] = "Si está marcado, las misiones disponibles se aceptan automáticamente"

M["ui.if_checked_a_screenshot_is_taken_automatically_w_64f3431d"] = "Si está marcado, se toma una captura de pantalla automáticamente cuando obtienes un logro (retraso de 1 segundo)"

M["ui.if_checked_you_no_longer_need_to_type_delete_whe_1fd04e3c"] = "Si está marcado, ya no necesitará escribir DELETE al destruir elementos raros.|n|nLos enlaces de elementos también aparecen en todas las ventanas de confirmación de destrucción."

M["ui.if_checked_your_gear_is_repaired_automatically_w_4401d1d4"] = "Si está marcado, su equipo se repara automáticamente cuando habla con un proveedor adecuado"

M["Если флажок установлен, то вы будете автоматически покидать тело после смерти на поле битвы.\\n\\nОднако, вы не возродитесь автоматически, если у вас есть возможность самовоскрешения (камень души, реинкарнация и т. д.)."] = "Si está marcado, liberas espíritu automáticamente después de morir en un campo de batalla.\\n\\nNo liberarás automáticamente si puedes resucitar a ti mismo (piedra de alma, reencarnación, etc.)."

M["ui.if_checked_hold_a_modifier_to_automate_turning_i_9d8bd8d8"] = "Si está marcado, mantenga presionado un modificador para automatizar la entrega y/or aceptar misiones.|n|nSi no está marcado, mantener presionado el modificador bloquea la automatización de misiones."

M["ui.if_checked_hold_a_modifier_to_repair_n_nif_unche_f1f52f7c"] = "Si está marcado, mantenga presionado un modificador para reparar.|n|nSi no está marcado, la reparación se ejecuta automáticamente, pero mantener presionado el modificador bloquea la reparación."

M["Жрец"] = "Sacerdote"

M["Журнал"] = "Registro"

M["ui.load_per_button_settings_da9cf32b"] = "Cargar configuración por botón"

M["ui.hide_delay_sec_876f99f1"] = "Ocultar retraso (seg)"

M["ui.replace_cffffd700esc_cancel_r_with_cffffd700ok_r_a26b5667"] = "Reemplace |cFFFFD700ESC/Cancel|r con |cFFFFD700OK|r en la ventana de opciones predeterminada"

M["ui.replaces_text_emoticons_in_chat_with_icons_8c0056be"] = "Reemplaza los emoticones de texto en el chat con íconos."

M["Запасной отступ курсора"] = "Relleno del cursor de reserva"

M["Затемнение текстур интерфейса"] = "Oscurecimiento de la textura de la interfaz"

M["Затемняет текстуры интерфейса Blizzard выбранным цветом"] = "Oscurece las texturas de la interfaz Blizzard con el color seleccionado"

M["Защитник Ледяных Пустошей"] = "Defensor de los Páramos Congelados"

M["ui.game_notifications_fe17712d"] = "Notificaciones del juego"

M["ui.player_f54f58cf"] = "Jugador"

M["Игрок: насколько растут"] = "Jugador: cantidad de crecimiento"

M["Игрок: предел роста"] = "Jugador: límite de crecimiento"

M["ui.player_height_offset_fb7fb1d6"] = "Jugador: desplazamiento de altura"

M["ui.player_width_offset_567c8644"] = "Reproductor: desplazamiento de ancho"

M["ui.y_axis_position_adjustment_7a98960a"] = "Ajuste de posición del eje Y"

M["ui.boss_notification_message_frame_06f631c4"] = "Marco de mensaje de notificación del jefe"

M["ui.modify_incoming_healing_248e5eff"] = "Modificar la curación entrante"

M["ui.modify_incoming_damage_3280ebff"] = "Modificar el daño entrante"

M["ui.change_character_aura_layout_b7eccd72"] = "Cambiar el diseño del aura del personaje"

M["ui.change_minimap_layout_0e98428c"] = "Cambiar el diseño del minimapa"

M["ui.change_frame_layout_15df02f4"] = "Cambiar diseño de marco"

M["ui.modify_combat_text_7190c89c"] = "Modificar texto de combate"

M["ui.modify_proc_text_869095c0"] = "Modificar el texto del proceso"

M["ui.changes_the_scale_of_enemy_arena_frames_deae5396"] = "Cambia la escala de los marcos de la arena enemiga."

M["ui.changes_the_scale_of_trinket_and_racial_ability__0874beee"] = "Cambia la escala de los íconos de baratijas y habilidades raciales."

M["ui.changes_the_position_and_width_of_the_raid_boss__4742cf1e"] = "Cambia la posición y el ancho del marco del mensaje del jefe de incursión."

M["ui.icons_f52d3f2f"] = "Iconos"

M["ui.right_side_icons_1e27bd5d"] = "Iconos del lado derecho"

M["ui.combat_indicator_302a8b8d"] = "Indicador de combate"

M["Индикаторы здоровья"] = "Indicadores de salud"

M["Инструменты"] = "Herramientas"

M["ui.interface_517c6d91"] = "Interfaz"

M["Информация"] = "Información"

M["ui.exceptions_always_stay_at_the_start_of_the_main__5c82d7e7"] = "Las excepciones siempre se sitúan al inicio de la bolsa principal. Hearthstone siempre ocupa el primer lugar."

M["ui.use_awesomewotlk_0cb182c4"] = "Utilice AwesomeWotlk"

M["Использовать на всех персонажах"] = "Usar en todos los personajes"

M["Исправление залипания стандартных Blizzard Boss1-Boss5 TargetFrame"] = "Arreglar el valor predeterminado atascado Blizzard Boss1-Boss5 TargetFrames"

M["Исправлять залипание фреймов боссов"] = "Reparar marcos de jefe atascados"

M["Новые сообщения сразу встают в раскладку и мягко въезжают снизу (как slide-in в CleanerChat / Glass), без наложения текста. Требуется /reload."] = "Los mensajes nuevos ocupan su lugar en el diseno y entran suavemente desde abajo (como CleanerChat / Glass), sin solaparse. Requiere /reload."

M["Для применения плавного появления сообщений требуется перезагрузка интерфейса."] = "Se requiere recargar la interfaz para aplicar la aparicion suave de mensajes."

M["Длительность анимации сдвига новых сообщений"] = "Duracion de la animacion de deslizamiento de mensajes nuevos"

M["Появление текста"] = "Aparicion del texto"

M["Плавное появление сообщений"] = "Aparicion suave de mensajes"

M["Новые сообщения плавно проявляются (как в CleanerChat / Glass): fade-in и мягкий сдвиг чата"] = "Los mensajes nuevos aparecen suavemente (como CleanerChat / Glass): fundido de entrada y deslizamiento suave del chat"

M["Длительность появления (сек)"] = "Duracion de aparicion (s)"

M["Длительность анимации появления нового сообщения"] = "Duracion de la animacion de aparicion de mensajes nuevos"

M["ui.text_fade_out_695d55d7"] = "Desvanecimiento del texto"

M["ui.send_channel_d03792b0"] = "Enviar canal"

M["Карта мира"] = "Mapa del mundo"

M["ui.modifier_key_47d87a5e"] = "Tecla modificadora"

M["Классическая WoW"] = "WoW clásico"

M["Классическая карта WoW"] = "Mapa clásico de WoW"

M["Стандартный внешний вид"] = "Aspecto predeterminado"

M["ui.class_rules_for_percent_display_e60e5762"] = "Reglas de clase para visualización de porcentajes"

M["Кнал \\\"%s\\\" , заблокирован."] = "El canal \"%s\" está bloqueado."

M["Кнал \\\"%s\\\" , разблокирован."] = "El canal \"%s\" está desbloqueado."

M["ui.chat_wheel_keybind_282669b7"] = "Combinación de teclas de la rueda de chat"

M["ui.mouse_button_for_moving_123aad3c"] = "Botón del ratón para moverse."

M["ui.button_on_the_main_backpack_window_d965220e"] = "Botón en la ventana principal de la mochila."

M["ui.addon_buttons_a8b1a2a2"] = "Botones de AddOns"

M["ui.when_this_text_is_in_the_edit_box_the_emoji_pick_180e3449"] = "Cuando este texto está en el cuadro de edición, se abre el selector de emoji. Al elegir un emoji, se reemplaza el disparador con su código."

M["ui.keep_the_wheel_on_screen_permanently_useful_for__177c09fe"] = "Mantén la rueda en la pantalla permanentemente. Útil para diseño y configuración."

M["ui.cffffd700_clear_r_command_to_clear_chat_839d8607"] = "|cFFFFD700/clear|r comando para borrar el chat"

M["ui.copy_cde00b19"] = "Copiar"

M["Красить полосу здоровья арены в цвет класса противника"] = "Colorea las barras de salud de la arena por clase de enemigo"

M["ui.where_to_send_the_phrase_on_keybind_release_adap_f607e4eb"] = "Dónde enviar la frase al liberar la combinación de teclas. Adaptativo: raid -> party -> say."

M["Левая кнопка мыши"] = "Botón izquierdo del ratón"

M["Луносвет"] = "Ciudad de Lunargenta"

M["ui.easy_item_destruction_a21a8503"] = "Fácil destrucción de objetos"

M["Маг"] = "Mago"

M["Макс. радиус курсора"] = "Radio máximo del cursor"

M["Макс. ширина фразы"] = "Ancho máximo de frase"

M["ui.maximum_boss_message_frame_width_in_pixels_f57756aa"] = "Ancho máximo del marco del mensaje del jefe en píxeles"

M["ui.maximum_amount_c742e541"] = "Importe máximo"

M["ui.maximum_player_abilities_shown_under_center_eb282904"] = "Las habilidades máximas del jugador se muestran debajo del centro."

M["Максимальное расстояние курсора от центра (0 = автоматически)."] = "Distancia máxima del cursor desde el centro (0 = automático)."

M["Максимум, на сколько могут вырасти иконки игрока. Например 0.10 = не больше +10% к обычному размеру."] = "Crecimiento máximo para los íconos de los jugadores. P.ej. 0,10 = no más del +10% del tamaño normal."

M["Максимум, на сколько могут вырасти центральные иконки. Например 0.08 = не больше +8% к обычному размеру."] = "Crecimiento máximo para los iconos centrales. P.ej. 0,08 = no más del +8% del tamaño normal."

M["ui.scale_e037e967"] = "Escala"

M["ui.fps_scale_5c092526"] = "Escala FPS"

M["Масштаб выбранной фразы"] = "Escala de frase seleccionada"

M["Масштаб выбранной фразы (1.0 = без увеличения)."] = "Escala de frase seleccionada (1,0 = sin zoom)."

M["ui.icon_scale_f9e60300"] = "Escala de iconos"

M["ui.aura_icon_scale_0_5_2_0_5d50bf2b"] = "Escala del icono del aura (0,5-2,0)"

M["ui.combat_indicator_scale_0_3_30_1_0_100_2_0_200_69def275"] = "Escala de indicadores de combate (0,3 = 30%, 1,0 = 100%, 2,0 = 200%)"

M["Масштаб фрейма баффов"] = "Escala de fotograma pulido"

M["ui.frame_scale_6bfd4954"] = "Escala de cuadro"

M["Масштаб фреймов (0.5 = 50%, 1.0 = 100%, 2.0 = 200%)"] = "Escala de fotograma (0,5 = 50 %, 1,0 = 100 %, 2,0 = 200 %)"

M["Менять размер иконок способностей игрока, когда меняется размер индикатора ElvUI."] = "Cambie el tamaño de los íconos de habilidades del jugador cuando cambie el tamaño de la placa de identificación ElvUI."

M["ui.resize_center_icons_control_cast_when_the_elvui__21f50f0c"] = "Cambie el tamaño de los iconos centrales (control/cast) cuando cambie el tamaño de la placa de identificación ElvUI."

M["ui.minimap_0caefe45"] = "Minimapa"

M["Мне это нужно"] = "Necesidad"

M["Модули"] = "Módulos"

M["ui.default_loot_roll_buttons_show_how_many_players__24676001"] = "Los botones de botín predeterminados muestran cuántos jugadores eligieron esa opción."

M["Набор в гильдии"] = "Reclutamiento del gremio"

M["ui.for_example_quest_completion_notifications_8918fbb8"] = "Por ejemplo, notificaciones de finalización de misiones."

M["Насколько иконки игрока увеличиваются вместе с индикатором. 0 - размер почти не меняется, 1 - растут почти как сам индикатор."] = "Cuánto crecen los iconos de los jugadores con la placa de identificación. 0: el tamaño apenas cambia, 1: crece casi como la propia placa de identificación."

M["ui.how_much_center_icons_grow_with_the_nameplate_0__df28993b"] = "Cuánto crecen los íconos centrales con la placa de identificación. 0: el tamaño apenas cambia, 1: crece casi como la propia placa de identificación."

M["ui.arena_frame_settings_aca20932"] = "Configuración del marco de arena"

M["ui.settings_985b5e0f"] = "Ajustes"

M["ui.settings_for_automatic_screenshots_on_achievemen_c4fdcb84"] = "Configuraciones para capturas de pantalla automáticas sobre logros"

M["ui.settings_for_auto_learning_all_available_trainer_73d06575"] = "Configuraciones para el aprendizaje automático de todas las habilidades de entrenador disponibles"

M["ui.settings_for_automatic_spirit_release_after_pvp__384ac560"] = "Configuraciones para la liberación automática de espíritu después de la muerte PVP"

M["ui.settings_for_automatic_quest_accept_and_turn_in_fd524cf9"] = "Configuración para aceptar y entregar misiones automáticamente"

M["ui.settings_for_automatic_equipment_repair_63e48fb9"] = "Configuraciones para reparación automática de equipos."

M["Настройки затемнения текстур интерфейса Blizzard"] = "Configuraciones para oscurecer las texturas de la interfaz Blizzard"

M["ui.fps_indicator_settings_while_alt_is_held_5b753e01"] = "FPS configuración del indicador mientras se mantiene presionada la tecla {SUI_MODIFIER}"

M["ui.combat_indicator_settings_2df3007e"] = "Configuración del indicador de combate"

M["ui.button_settings_3f16a9fc"] = "Configuración de botones"

M["ui.settings_for_combat_text_starting_with_damage_on_bf4a0f1a"] = "Configuraciones para texto de combate que comienza con '<' (daño al jugador)"

M["ui.display_settings_91ae2667"] = "Ajustes de visualización"

M["ui.settings_for_timers_on_spell_cast_bars_fc2652df"] = "Configuraciones para temporizadores en barras de lanzamiento de hechizos"

M["ui.blizzard_window_move_settings_76817d68"] = "Blizzard configuración de movimiento de ventana"

M["ui.tooltip_position_and_instant_hide_settings_f67a64db"] = "Posición de información sobre herramientas y configuración de ocultación instantánea"

M["ui.combat_text_offset_and_hide_settings_healing_dam_1b3c3367"] = "Combatir la compensación de texto y ocultar configuraciones (curación, daño)"

M["ui.settings_for_combat_text_starting_with_healing_43350f9f"] = "Configuraciones para texto de combate que comienza con '+' (curación)"

M["ui.settings_for_combat_text_starting_with_damage_f1a1c38f"] = "Configuraciones para texto de combate que comienza con '-' (daño)"

M["ui.zone_text_settings_848cc28a"] = "Configuración de texto de zona"

M["ui.raid_boss_event_notification_settings_0f4ae846"] = "Configuración de notificación de eventos del jefe de incursión"

M["ui.mouse_control_settings_c601f0a9"] = "Configuración de control del ratón"

M["ui.focus_target_settings_f315d58d"] = "Configuración del objetivo de enfoque"

M["Не выбрано"] = "Ninguno seleccionado"

M["Не обнаружен"] = "No detectado"

M["Не откажусь"] = "Codicia"

M["Не отображать"] = "No mostrar"

M["Необходимо перезагрузить интерфейс, чтобы применить изменения."] = "Es necesario recargar la interfaz para aplicar los cambios."

M["Нет Lua-маркера"] = "Sin marcador Lua"

M["Нету"] = "Ninguno"

M["ui.page_number_56f18b2b"] = "Número de página"

M["Обзор"] = "Resumen"

M["ui.chat_bubbles_d38e3070"] = "Bocadillos de chat"

M["Обнаружен"] = "Detectado"

M["ui.refresh_button_list_e5228731"] = "Actualizar lista de botones"

M["Оборона"] = "Defensa"

M["ui.countdown_1f080ebd"] = "Cuenta atrás"

M["Общая"] = "General"

M["Общий"] = "General"

M["ui.announce_with_cffffd700alt_r_left_click_a4f79170"] = "Anuncie con |cFFFFD700Alt|r + Left-Click"

M["ui.announce_buffs_and_debuffs_89fe5ee8"] = "Anunciar ventajas y desventajas"

M["ui.announce_health_and_mana_a102e915"] = "Anunciar salud y maná."

M["ui.announce_ability_status_bb5cdbb2"] = "Anunciar el estado de la habilidad"

M["Огненный шар"] = "Bola de Fuego"

M["Один и тот же профиль будет автоматически применяться ко всем персонажам (как в Details)."] = "El mismo perfil se aplica automáticamente a todos los personajes (como Details)."

M["Ожидает неймплейты"] = "Esperando nameplates"

M["ui.bank_window_100c00b8"] = "ventana del banco"

M["ui.chat_tooltip_window_373a9c2a"] = "Ventana de información sobre herramientas de chat"

M["ui.player_bag_window_bc5f6679"] = "Ventana de bolsa de jugador"

M["ui.chat_window_f5d1e5ea"] = "Ventana de chat"

M["ui.color_player_names_by_class_when_they_are_mentio_325cbe24"] = "Colorear los nombres de los jugadores con el color de su clase cuando se les menciona."

M["ui.color_mentioned_player_names_by_class_in_speech__3b0345ca"] = "Colorear los nombres mencionados con el color de clase en los bocadillos sobre los personajes.\n\n|cffff8080Afecta al rendimiento:|r los bocadillos son marcos sin nombre y sin eventos, así que hay que buscarlos sondeando WorldFrame varias veces por segundo. Si los emojis en bocadillos ya están activos, no hay coste extra."

M["ui.color_mentioned_player_names_by_class_in_the_cha_104444c3"] = "Colorear los nombres mencionados con el color de clase en la ventana de chat."

M["Оргриммар"] = "Orgrimmar"

M["ui.original_errors_are_only_visible_while_holding_c_45628329"] = "Los errores originales solo son visibles mientras se mantiene presionado {SUI_MODIFIER}"

M["ui.general_d40de76d"] = "General"

M["ui.main_11355a29"] = "Principal"

M["Ответить"] = "Responder"

M["ui.a_separate_block_for_important_errors_you_still__838c4763"] = "Un bloque separado para errores importantes que aún desea ver con el filtro activado, p. \"El inventario está lleno\" o \"Debes esperar\", para que no se pierdan entre otros mensajes."

M["ui.disable_combat_text_on_the_cffffd700player_r_fra_a0a8fca4"] = "Deshabilitar el texto de combate en el marco |cFFFFD700player|r"

M["ui.disable_combat_text_on_the_cffffd700pet_r_frame_07302073"] = "Desactiva el texto de combate en el marco |cFFFFD700pet|r"

M["ui.opens_the_emoji_picker_when_the_set_text_is_type_5c6200b1"] = "Abre el selector de emoji cuando se escribe el texto establecido en el cuadro de edición del chat."

M["ui.open_emoji_on_trigger_05a01e22"] = "Abrir emoji al disparar"

M["Отображать (со смещением)"] = "Pantalla (con compensación)"

M["ui.display_on_1d702810"] = "Mostrar en"

M["ui.display_205c4b9e"] = "Visualización"

M["Отображение фраз"] = "Visualización de frases"

M["ui.send_filter_exceptions_to_chat_b4865e8b"] = "Enviar excepciones de filtro al chat"

M["Отступ курсора от края слайсов (по умолчанию - половина размера иконки)."] = "Relleno del cursor desde los bordes del corte (predeterminado: la mitad del tamaño del icono)."

M["Отступ между иконкой и числом"] = "Relleno entre icono y número"

M["Отступ от края слайсов"] = "Relleno de bordes cortados"

M["Падение Короля-лича"] = "Caída del Rey Exánime"

M["ui.chat_panel_a1c1b2a0"] = "Panel de chat"

M["ui.reload_da28911d"] = "Recargar"

M["Перезарядка и таймеры"] = "Reutilizaciones y temporizadores"

M["Переключить активный профиль для этого персонажа."] = "Cambia el perfil activo de este personaje."

M["ui.move_zone_text_onto_the_minimap_0b2b83a1"] = "Mover el texto de la zona al minimapa"

M["ui.camera.max_zoom"] = "Distancia máxima de la cámara"
M["ui.camera.max_zoom_help"] = "Establece el límite de distancia al cambiar el valor o cargar el perfil. Al desactivarlo se conservan los ajustes actuales de la cámara."
M["ui.move_blizzard_windows_a183d3af"] = "Mover ventanas Blizzard"

M["ui.rebind_loot_windows_fa91bfa9"] = "Volver a vincular ventanas de botín"

M["Пересказать"] = "volver a contar"

M["ui.pets_61161ec5"] = "Mascotas"

M["ui.smoothly_fade_text_indicators_in_when_entering_c_f5a16181"] = "Los indicadores de texto se desvanecen suavemente al entrar en combate y desaparecer al salir"

M["ui.smooth_fade_in_out_642867f1"] = "Desvanecimiento suave/out"

M["ui.smoothness_26288c80"] = "Suavidad"

M["По центру"] = "Centrado"

M["Подгород"] = "Entrañas"

M["ui.highlight_dispellable_buffs_on_target_focus_54acb02a"] = "Resalta los beneficios disipables en el objetivo/focus"

M["ui.dispel_highlight_8492a126"] = "Disipar resaltado"

M["Подтвердить действие?"] = "¿Confirmar acción?"

M["ui.lets_you_focus_a_target_using_the_selected_modif_cb3c84b0"] = "Le permite enfocar un objetivo usando el modificador seleccionado + clic izquierdo"

M["ui.positions_915474ec"] = "Posiciones"

M["ui.positions_and_scale_14cee8fd"] = "Posiciones y escala"

M["Позиции фраз"] = "Posiciones de frases"

M["ui.position_e0984603"] = "Posición"

M["ui.window_position_8bd803cf"] = "Posición de la ventana"

M["Поиск спутников"] = "Búsqueda de compañeros"

M["Показать 2 арена фрейма"] = "Mostrar 2 marcos de arena"

M["Показать 2 тестовых фрейма"] = "Mostrar 2 cuadros de prueba"

M["Показать 3 арена фрейма"] = "Mostrar 3 cuadros de arena"

M["Показать 3 тестовых фрейма"] = "Mostrar 3 cuadros de prueba"

M["Показать 5 арена фреймов"] = "Mostrar 5 cuadros de arena"

M["Показать 5 тестовых фреймов"] = "Mostrar 5 cuadros de prueba"

M["Показать вспомогательную сетку при перемещении"] = "Mostrar cuadrícula auxiliar mientras se mueve"

M["ui.show_a_green_frame_to_drag_the_arena_container_340acd5f"] = "Muestra un marco verde para arrastrar el contenedor de arena."

M["ui.show_button_3d63b405"] = "Mostrar botón"

M["ui.show_emoji_picker_button_0180a567"] = "Mostrar botón selector de emoji"

M["ui.show_a_drag_frame_for_incoming_damage_text_posit_16e942b2"] = "Mostrar un marco de arrastre para la posición (-) del texto de daño entrante"

M["ui.show_a_drag_frame_for_healing_text_position_7802f8b4"] = "Mostrar un marco de arrastre para corregir la posición del texto (+)"

M["ui.show_a_drag_frame_for_damage_text_position_fe3b4916"] = "Mostrar un marco de arrastre para la posición del texto dañado (<)"

M["ui.show_a_frame_and_box_to_drag_the_minimap_a2e3ff8d"] = "Mostrar un marco y un cuadro para arrastrar el minimapa"

M["Показать рамку и окошко для перетаскивания фрейма баффов"] = "Mostrar un marco y un cuadro para arrastrar el marco de mejora"

M["ui.show_a_frame_and_box_to_drag_the_player_frame_273d79c4"] = "Mostrar un marco y un cuadro para arrastrar el marco del reproductor."

M["ui.show_a_frame_and_box_to_drag_the_focus_frame_85480b1a"] = "Mostrar un marco y un cuadro para arrastrar el marco de enfoque"

M["ui.show_a_frame_and_box_to_drag_the_target_frame_cc579683"] = "Mostrar un marco y un cuadro para arrastrar el marco de destino"

M["Показать сетку выравнивания"] = "Mostrar cuadrícula de alineación"

M["ui.show_random_icons_on_nearby_existing_nameplates__c2e599f3"] = "Muestra iconos aleatorios en placas de identificación existentes cercanas (por ejemplo, un muñeco de entrenamiento)."

M["ui.show_hide_the_global_alignment_grid_3d1eb363"] = "Mostrar/hide la cuadrícula de alineación global"

M["ui.shows_fps_in_the_top_left_corner_while_holding_c_edc99e0d"] = "Muestra FPS en la esquina superior izquierda mientras mantiene presionado {SUI_MODIFIER}"

M["ui.shows_a_button_near_chat_to_open_the_emoji_picke_286b0048"] = "Muestra un botón cerca del chat para abrir el selector de emoji."

M["ui.shows_remaining_character_count_while_typing_a_c_62028679"] = "Muestra el recuento de caracteres restantes mientras escribe un mensaje de chat."

M["ui.shows_remaining_flight_time_while_airborne_with__a62f782b"] = "Muestra el tiempo de vuelo restante mientras estás en el aire con un maestro de vuelo: cuánto falta para llegar."

M["ui.shows_a_countdown_timer_in_the_screen_center_unt_13b97172"] = "Muestra los últimos 15 segundos antes del inicio de la arena o del campo de batalla en el centro de la pantalla."

M["ui.shows_a_countdown_on_party_raid_invite_and_dunge_ea691b2e"] = "Muestra una cuenta atrás en los diálogos de invitación al grupo/raid y de preparación para la mazmorra."

M["ui.show_fps_while_holding_cffffd700alt_r_ef22a0a6"] = "Mostrar FPS mientras mantiene presionado {SUI_MODIFIER}"

M["ui.show_pvp_timer_while_holding_cffffd700alt_r_d864049e"] = "Muestra el temporizador PVP mientras mantienes presionado {SUI_MODIFIER}"

M["ui.show_pvp_timer_only_while_alt_is_held_1762e166"] = "Mostrar el temporizador PVP solo mientras se mantiene presionada la tecla {SUI_MODIFIER}"

M["ui.show_during_combat_7ee0fb06"] = "Mostrar durante el combate"

M["ui.show_the_combat_indicator_on_player_target_and_f_efc174e8"] = "Muestra el indicador de combate en los cuadros de jugador, objetivo y enfoque."

M["ui.always_show_the_wheel_e2b56611"] = "Muestra siempre la rueda."

M["Показывать курсор при выборе секторов (вне центрального круга)."] = "Muestra el cursor al seleccionar sectores (fuera del círculo central)."

M["ui.show_original_errors_only_with_cffffd700alt_r_496ec38a"] = "Mostrar errores solo con {SUI_MODIFIER}"

M["ui.show_remaining_characters_in_the_chat_edit_box_b9c3b65e"] = "Mostrar los caracteres restantes en el cuadro de edición del chat"

M["ui.show_the_chat_panel_only_while_holding_alt_666ebf06"] = "Mostrar el panel de chat solo mientras mantiene presionada la tecla {SUI_MODIFIER}"

M["ui.show_while_holding_cffffd700alt_r_59389ba9"] = "Mostrar mientras mantiene presionado {SUI_MODIFIER}"

M["ui.show_cffffd700focus_r_health_percent_b9d9d628"] = "Mostrar |cFFFFD700enfoque|r porcentaje de salud"

M["ui.show_cffffd700focus_r_health_percent_on_the_fram_b5847a0d"] = "Mostrar |cFFFFD700focus|r porcentaje de salud en el marco"

M["ui.show_cffffd700target_r_health_percent_98bb6aa1"] = "Mostrar |cFFFFD700objetivo|r porcentaje de salud"

M["ui.show_cffffd700target_r_health_percent_on_the_fra_2cc2e515"] = "Mostrar |cFFFFD700objetivo|r porcentaje de salud en el marco"

M["ui.show_health_percents_only_while_alt_is_held_720fab1a"] = "Mostrar porcentajes de salud solo mientras se mantiene presionada la tecla {SUI_MODIFIER}"

M["ui.show_percents_while_holding_cffffd700alt_r_c645b06e"] = "Mostrar porcentajes mientras mantiene presionado {SUI_MODIFIER}"

M["ui.show_counters_on_loot_roll_icons_ee0c0f95"] = "Mostrar contadores en los iconos de la tirada de botín"

M["ui.show_timer_on_the_player_cast_bar_1e84cf71"] = "Mostrar temporizador en la barra de transmisión del jugador"

M["ui.show_timer_on_the_focus_cast_bar_937e6901"] = "Mostrar temporizador en la barra de transmisión de enfoque"

M["ui.show_timer_on_the_target_cast_bar_d453d24f"] = "Mostrar cronómetro en la barra de lanzamiento del objetivo"

M["ui.always_show_text_indicators_hp_mp_text_during_co_a0a7bf5c"] = "Mostrar siempre indicadores de texto (texto HP/MP) durante el combate"

M["ui.show_text_indicators_hp_mp_text_only_while_alt_i_62a2f79f"] = "Mostrar indicadores de texto (HP/MP texto) solo mientras se mantiene presionada la tecla {SUI_MODIFIER}"

M["ui.show_tooltip_at_cursor_ac465dc3"] = "Mostrar información sobre herramientas en el cursor"

M["ui.release_spirit_in_pvp_aa101ea7"] = "Liberar espíritu en JcJ"

M["ui.search_field_on_the_main_backpack_window_left_of_658c576d"] = "Campo de búsqueda en la ventana principal de la mochila (a la izquierda del botón de clasificación)"

M["ui.experience_bar_166a7881"] = "Barra de experiencia"

M["ui.reputation_bar_af35bfcb"] = "Barra de reputación"

M["ui.bars_7dc1159f"] = "Barras"

M["ui.cffffd700target_r_health_threshold_bb9e97c5"] = "|cFFFFD700Objetivo|r umbral de salud (%)"

M["ui.cffffd700target_r_health_threshold_percent_1_100_c5c99f42"] = "|cFFFFD700Objetivo|r porcentaje de umbral de salud (1-100)"

M["ui.build_controls_for_each_found_button_heavy_runs__66847608"] = "Cree controles para cada botón encontrado (pesado; se ejecuta bajo demanda)"

M["Правая кнопка мыши"] = "Botón derecho del ratón"

M["ui.right_click_cffffd700open_calendar_r_a49beabb"] = "Right-Click |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:328:409|t - |cFFFFD700Abrir calendario|r"

M["ui.right_clicking_enemy_arena_frames_sets_them_as_f_cde93033"] = "Al hacer clic con el botón derecho en los marcos de la arena enemiga, estos se configuran como foco (sin modificador)"

M["ui.prevents_accidentally_closing_the_default_option_42ff541f"] = "Evita cerrar accidentalmente la ventana de opciones predeterminadas: |cFFFFD700ESC|r guarda cambios como |cFFFFD700OK|r en lugar de cancelarlos."

M["ui.with_cffffd700alt_r_left_click_on_a_player_targe_b6d4a837"] = "Con |cFFFFD700Alt|r + Left-Click en un icono de jugador, objetivo o mejora de enfoque/debuff, publica el enlace del hechizo para chatear. Solo clic del mouse, no combinaciones de teclas."

M["ui.with_cffffd700alt_r_left_click_on_an_ability_but_5a5029ba"] = "Con |cFFFFD700Alt|r + Left-Click en un botón de habilidad, publica el estado para chatear: listo / en tiempo de reutilización / recursos insuficientes. Solo clic del mouse, no combinaciones de teclas."

M["ui.with_cffffd700alt_r_left_click_on_player_target__8339c727"] = "Con |cFFFFD700Alt|r + Left-Click en las barras de jugador, objetivo o enfoque HP/MP, publica la salud actual o el porcentaje de maná para chatear. Solo clic del mouse, no combinaciones de teclas."

M["ui.on_invites_7cf9b0df"] = "En invitaciones"

M["ui.automatically_sell_gray_items_when_talking_to_a__79f9d89b"] = "Vender automáticamente artículos grises al hablar con un proveedor"

M["ui.anchors_the_tooltip_to_the_cursor_and_hides_it_i_3e374c09"] = "Ancla la información sobre herramientas al cursor y la oculta al instante."

M["Применить"] = "Aplicar"

M["Применить все настройки"] = "Aplicar todos los ajustes"

M["ui.apply_module_status_change_reload_ui_93a23593"] = "Aplicar cambio de estado del módulo (Recargar UI)"

M["ui.accept_available_quests_automatically_abb42250"] = "Aceptar misiones disponibles automáticamente"

M["Проверка..."] = "Comprobando..."

M["ui.transparency_94a43d8b"] = "Transparencia"

M["ui.aura_icon_transparency_0_1_e6fef222"] = "Transparencia del icono de aura (0-1)"

M["ui.micro_menu_button_transparency_0_invisible_1_ful_404986db"] = "Transparencia del botón del micromenú (0 = invisible, 1 = completamente visible)"

M["ui.bag_button_transparency_0_invisible_1_fully_visi_e03a0265"] = "Transparencia de los botones de bolsas (0 = invisible, 1 = completamente visible)"

M["ui.micro_menu_transparency_de97cb0a"] = "Transparencia del micromenú"

M["ui.outline_transparency_c422cce3"] = "Transparencia del esquema"

M["ui.button_outline_transparency_0_invisible_1_fully__73691cd0"] = "Transparencia del contorno del botón (0 = invisible, 1 = completamente visible)"

M["ui.mouse_wheel_cffffd700zoom_in_and_out_r_9107be69"] = "Rueda del mouse |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:122:203|t: |cFFFFD700Acercar y alejar|r"

M["ui.sound_when_zooming_in_and_out_66b50559"] = "Sonido al acercar y alejar"

M["ui.plays_the_standard_minimap_zoom_button_sound_whe_5bbb8616"] = "Reproduce el sonido estándar de los botones de zoom del minimapa al usar la rueda del ratón."

M["Профили"] = "Perfiles"

M["Профили и перенос"] = "Perfiles y transferencia"

M["ui.health_percents_21a5d614"] = "Porcentajes de salud"

M["Путешествия и PvP"] = "Viaje y PvP"

M["Пятнадцать секунд до начала боя на арене!"] = "¡Quince segundos hasta que comience la batalla en la arena!"

M["ui.size_572095d4"] = "Tamaño"

M["ui.fps_indicator_size_while_holding_cffffd700alt_r__4d314bdb"] = "FPS tamaño del indicador mientras se mantiene presionado {SUI_MODIFIER} (0,50 - 2,00)"

M["Размер внешнего курсора"] = "Tamaño del cursor exterior"

M["ui.size_of_other_effect_icons_immunities_buffs_next_ca5f4016"] = "Tamaño de los íconos de otros efectos (inmunidades, ventajas) junto a la movilidad"

M["ui.size_of_center_control_effect_icons_cc_e8dc73f5"] = "Tamaño de los iconos de efectos de control central (cc)"

M["ui.size_of_cast_effect_icons_silence_interrupts_rig_1e3677da"] = "Tamaño de los iconos de efectos de emisión (silencio, interrupciones) derecho de control"

M["ui.size_of_mobility_effect_icons_snare_roots_right__dc57e8f0"] = "Tamaño de los iconos de efectos de movilidad (caja, raíces) a la derecha de la placa de identificación"

M["ui.icon_size_040a2fda"] = "Tamaño del icono"

M["Размер иконок валюты"] = "Tamaño del icono de moneda"

M["Размер иконок денег"] = "Tamaño del icono de dinero"

M["ui.size_of_player_ability_icons_under_the_main_icon_a2b811be"] = "Tamaño de los íconos de habilidades del jugador debajo de los íconos principales"

M["ui.size_when_the_nameplate_changes_9977f219"] = "Tamaño cuando cambia la placa de identificación"

M["Размер текста валюты"] = "Tamaño del texto de moneda"

M["ui.stack_text_size_6e033e33"] = "Tamaño del texto de la pila"

M["ui.item_level_text_size_ac5261bb"] = "Tamaño del texto a nivel de elemento"

M["Размер текстуры внешнего курсора."] = "Tamaño de la textura del cursor exterior."

M["ui.font_size_in_the_chat_tab_menu_63fe4c3f"] = "Tamaño de fuente en el menú de la pestaña de chat"

M["Размер шрифта фраз"] = "Tamaño de fuente de frase"

M["ui.size_cast_b446bc98"] = "Tamaño: Fundido"

M["ui.size_control_9c7a5988"] = "Tamaño: Controlar"

M["ui.size_mobility_470c942f"] = "Tamaño: Movilidad"

M["ui.size_other_1dfc1618"] = "Tamaño: Otro"

M["ui.sizes_and_display_b2c242b8"] = "Tamaños y visualización"

M["Разрешить изменение масштаба фреймов игрока, цели и фокуса"] = "Permitir escalar marcos de reproductor, objetivo y enfoque."

M["ui.allow_repositioning_player_target_and_focus_fram_b20d754f"] = "Permitir reposicionar el reproductor, el objetivo y los marcos de enfoque."

M["Расположение валюты"] = "Diseño de moneda"

M["ui.layout_and_testing_f141a003"] = "Diseño y prueba"

M["ui.place_auras_above_the_frame_a3459051"] = "Colocar las auras encima del marco"

M["Распылить"] = "Desencantar"

M["ui.spacing_between_icons_a9f8eb20"] = "Espaciado entre iconos"

M["ui.spacing_between_player_ability_icons_player_abil_8180c607"] = "Espaciado entre los íconos de habilidades del jugador (solo bloqueo de habilidades del jugador)"

M["Расстояние фраз от края центрального круга."] = "Distancia de la frase desde el borde del círculo central."

M["ui.registers_slash_commands_cffffd700_clear_r_cffff_d4aaeb7c"] = "Registra los comandos de barra diagonal |cFFFFD700/clear|r, |cFFFFD700/claer|r (error tipográfico) y |cFFFFD700/сдуфк|r (las mismas teclas en un diseño ruso): borra el texto en todas las ventanas de chat predeterminadas (igual que ChatFrame:Clear())."

M["ui.mode_3f53fb87"] = "Modo"

M["ui.damage_processing_mode_hide_completely_or_show_w_7b5a037a"] = "Modo de procesamiento de daños: ocultar completamente o mostrar con un desplazamiento"

M["Режим совместимости"] = "Modo de compatibilidad"

M["Режим сумок: стандартные Blizzard или объединённая ElvUI-сумка"] = "Modo bolsa: bolsa predeterminada Blizzard o combinada ElvUI"

M["ui.equipment_repair_806245d8"] = "Reparación de equipo"

M["ui.next_to_your_team_rating_on_the_pvp_tab_shows_ho_5a06b2d9"] = "Junto a la clasificación de tu equipo en la pestaña PvP, se muestra cuántos puntos de arena ganas con la clasificación actual."

M["ui.reset_bank_position_3f565b73"] = "Restablecer la posición del banco"

M["ui.reset_bag_position_bb9e3d7b"] = "Restablecer la posición de la bolsa"

M["Сбросить фильтры"] = "Restablecer filtros"

M["Свободное перемещение"] = "Movimiento libre"

M["Свободное перемещение |cff00ff00(вкл)|r"] = "Movimiento libre |cff00ff00(activado)|r"

M["ui.turn_in_completed_quests_automatically_47a2354a"] = "Entregar misiones completadas automáticamente"

M["ui.alignment_grid_32c21f28"] = "Cuadrícula de alineación"

M["Синхронизирует BossNTargetFrame с UnitExists и надпись «Мертва» с UnitHealth (как TargetFrame_CheckDead). Нужно, когда сервер не шлёт engage/UNIT_HEALTH - в т.ч. боссы, которые воскресают."] = "Mantiene BossNTargetFrame sincronizado con UnitExists y la etiqueta \"Muerto\" con UnitHealth (como TargetFrame_CheckDead). Necesario cuando el servidor no envía compromiso/UNIT_HEALTH, incluidos los jefes que resucitarán."

M["Система"] = "Sistema"

M["ui.system_messages_b49f1ebf"] = "Mensajes del sistema"

M["ui.scan_the_minimap_and_add_found_addon_buttons_37c2608d"] = "Escanee el minimapa y agregue botones complementarios encontrados"

M["Скопировать настройки выбранного профиля в текущий активный."] = "Copie la configuración del perfil seleccionado al perfil activo actual."

M["Скопировать профиль из"] = "Copiar perfil de"

M["Скорость анимации фразы"] = "Velocidad de animación de frases"

M["Скорость плавного увеличения выбранной фразы."] = "Velocidad de zoom suave para la frase seleccionada."

M["ui.always_hide_001db559"] = "Ocultar siempre"

M["ui.hide_managed_buttons_and_show_them_when_clicking_8d5c124a"] = "Ocultar botones administrados y mostrarlos al hacer clic en el minimapa"

M["ui.hide_addon_buttons_cffffd700display_left_click_r_f8ce48a6"] = "Ocultar botones complementarios (|cFFFFD700Mostrar: Left-Click|r |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t)"

M["ui.hide_cffffd700player_r_pvp_icons_24e7dd7c"] = "Ocultar iconos |cFFFFD700jugador|r PVP"

M["ui.hide_cffffd700focus_r_pvp_icons_b7ad6da8"] = "Ocultar iconos |cFFFFD700focus|r PVP"

M["ui.hide_cffffd700target_r_pvp_icons_789ac413"] = "Ocultar iconos |cFFFFD700objetivo|r PVP"

M["ui.hide_pvp_icons_on_the_cffffd700player_r_frame_8fe0217e"] = "Ocultar iconos PVP en el marco |cFFFFD700jugador|r"

M["ui.hide_pvp_icons_on_the_cffffd700focus_r_frame_5975a54b"] = "Ocultar iconos PVP en el marco |cFFFFD700focus|r"

M["ui.hide_pvp_icons_on_the_cffffd700target_r_frame_21dbbf96"] = "Ocultar iconos PVP en el marco |cFFFFD700destino|r"

M["ui.hide_pvp_timer_47e95358"] = "Ocultar temporizador PVP"

M["ui.hide_auras_cb2fefbd"] = "Ocultar auras"

M["Скрыть ауры \\\"|cFFFFD700цели цели|r\\\""] = "Ocultar auras \"|cFFFFD700objetivo del objetivo|r\""

M["ui.hide_cffffd700focus_r_auras_918bc10f"] = "Ocultar |cFFFFD700enfoque|r auras"

M["ui.hide_cffffd700target_r_auras_72df384d"] = "Ocultar auras del |cFFFFD700objetivo|r"

M["Скрыть ауры на фрейме \\\"|cFFFFD700цели цели|r\\\""] = "Ocultar auras en el marco \"|cFFFFD700objetivo del objetivo|r\""

M["ui.hide_auras_on_the_cffffd700focus_r_frame_9031f385"] = "Ocultar auras en el marco |cFFFFD700focus|r"

M["ui.hide_auras_on_the_cffffd700target_r_frame_d941c4c1"] = "Ocultar auras en el marco del |cFFFFD700objetivo|r"

M["Скрыть горячие клавиши"] = "Ocultar teclas rápidas"

M["ui.hide_calendar_e1323dc8"] = "Ocultar calendario"

M["ui.hide_zoom_buttons_e27a1f18"] = "Ocultar botones de zoom"

M["ui.hide_world_map_button_64e5bca0"] = "Botón Ocultar mapa mundial"

M["ui.hide_tracking_button_5fe9de65"] = "Ocultar botón de seguimiento"

M["ui.hide_the_border_around_zone_text_cf838d97"] = "Ocultar el borde alrededor del texto de la zona"

M["ui.hide_pvp_status_timer_838184ed"] = "Ocultar temporizador de estado PVP"

M["ui.hide_damage_and_healing_text_on_the_cffffd700pla_32c58c87"] = "Ocultar texto de daño y curación en el marco |cFFFFD700jugador|r"

M["ui.hide_damage_and_healing_text_on_the_cffffd700pet_c00908fc"] = "Ocultar daño y texto de curación en el marco |cFFFFD700pet|r"

M["ui.hide_clock_813eb2d2"] = "Ocultar reloj"

M["Слава рейдеру Ледяной Короны"] = "Gloria del asaltante de la Corona de Hielo"

M["Слева"] = "Izquierda"

M["ui.cast_vertical_offset_2aa792c5"] = "Desplazamiento vertical fundido"

M["ui.cast_horizontal_offset_12b0629b"] = "Desplazamiento horizontal fundido"

M["ui.other_vertical_offset_ff442f1f"] = "Otro desplazamiento vertical"

M["ui.other_horizontal_offset_ab32f329"] = "Otro desplazamiento horizontal"

M["ui.rogue_offset_acc825a0"] = "compensación deshonesta"

M["ui.elite_mob_offset_a1e8986d"] = "Compensación de la mafia de élite"

M["ui.extra_exceptions_frame_y_offset_c601811d"] = "Desplazamiento Y del marco de excepciones adicionales"

M["ui.x_offset_0b923c73"] = "desplazamiento X"

M["ui.y_offset_f7f3fdd7"] = "Desplazamiento Y"

M["ui.offset_when_the_nameplate_changes_f17b1503"] = "Compensación cuando cambia la placa de identificación"

M["ui.y_offset_with_pet_bar_772d6200"] = "Desplazamiento en Y con barra mascota"

M["Смещение фраз"] = "Desplazamiento de frase"

M["ui.special_case_offsets_6580e057"] = "Compensaciones de casos especiales"

M["ui.shortens_overly_long_pet_names_for_readability_ae487466"] = "Acorta los nombres de mascotas demasiado largos para facilitar la lectura"

M["ui.shorten_long_pet_names_97c879d9"] = "Acortar los nombres largos de mascotas"

M["ui.channel_abbreviations_96a4fe5f"] = "Abreviaturas de canales"

M["ui.messages_in_this_list_are_never_shown_even_while_36c1c24f"] = "Los mensajes de esta lista nunca se muestran, incluso mientras se mantiene presionado {SUI_MODIFIER}."

M["Сохранить"] = "Guardar"

M["Сохранить профиль как"] = "Guardar perfil como"

M["ui.filter_list_fd691308"] = "Lista de filtros"

M["ui.player_abilities_8dc65c16"] = "Habilidades del jugador"

M["Способность пока недоступна."] = "La habilidad aún no está disponible."

M["Справа"] = "Derecha"

M["ui.right_height_offset_f47c6caa"] = "Derecha: compensación de altura"

M["ui.right_width_offset_c61b4722"] = "Derecha: desplazamiento de ancho"

M["ui.middle_click_mouse_wheel_click_cffffd700tracking_938494e9"] = "Middle-Click (clic con la rueda del mouse) |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:122:203|t - |cFFFFD700Menú de seguimiento|r"

M["Средняя кнопка мыши"] = "Botón central del ratón"

M["Стальгорн"] = "Forjaz"

M["ui.default_bags_ed7cb2d0"] = "Bolsas predeterminadas"

M["Стандартные сумки WoW или объединённая ElvUI-сумка. Требуется /reload."] = "Bolsas WoW predeterminadas o bolsa ElvUI combinada. Requiere /reload."

M["Сульфурас"] = "Sulfuras"

M["ui.bags_a5b99f75"] = "Bolsas"

M["ui.timers_on_cast_bars_05596314"] = "Temporizadores en barras fundidas."

M["ui.timers_46d928b9"] = "Temporizadores"

M["Таймеры обратного отсчёта:\\n* При приглашениях - на окне приглашения в группу/рейд и в диалоге готовности подземелья (LFG).\\n* До открытия дверей - в центре экрана перед стартом арены или поля боя."] = "Temporizadores de cuenta regresiva:\\n* En invitaciones: en grupo/raid diálogos de invitación y mazmorra lista (LFG).\\n* Hasta que se abran las puertas: centro de pantalla antes de que comience la arena o el campo de batalla."

M["Таласский клинок"] = "Quel'Delar"

M["Текст"] = "Texto"

M["ui.combat_text_3528d535"] = "Texto de combate"

M["ui.combat_text_on_frames_54ab9429"] = "Texto de combate en marcos."

M["ui.indicator_text_771c2829"] = "Texto indicador"

M["ui.message_text_or_part_of_it_to_filter_df921724"] = "Texto del mensaje (o parte del mismo) para filtrar"

M["Текст сообщения (или его часть), которое нужно всегда скрывать"] = "Texto del mensaje (o parte de él) que siempre debe estar oculto"

M["ui.message_text_or_part_of_it_to_add_to_the_list_4c5daeb5"] = "Texto del mensaje (o parte del mismo) para agregar a la lista"

M["ui.text_indicators_612c7caf"] = "Indicadores de texto"

M["ui.phrase_texts_9d3f3515"] = "Textos de frases"

M["Текущий профиль:"] = "Perfil actual:"

M["ui.test_mode_562448df"] = "Modo de prueba"

M["ui.type_d4a6795c"] = "Tipo"

M["ui.spell_type_a8e05dbc"] = "Tipo de hechizo"

M["ui.bag_type_9f34d553"] = "Tipo de bolsa"

M["ui.only_while_holding_cffffd700alt_r_51e31293"] = "Solo mientras mantienes presionado {SUI_MODIFIER}"

M["Торговля"] = "Comercio"

M["ui.anchor_point_222108b8"] = "Punto de anclaje"

M["ui.require_modifier_key_ce65d54d"] = "Requerir tecla modificadora"

M["ui.require_modifier_key_for_automation_2b876ce5"] = "Requerir tecla modificadora para la automatización"

M["ui.emoji_open_trigger_ab229167"] = "Gatillo abierto emoji"

M["Тринкеты и расовые способности"] = "Baratijas y habilidades raciales."

M["ui.tooltip_at_cursor_only_works_while_holding_cffff_d0f0df5b"] = "La información sobre herramientas en el cursor solo funciona mientras se mantiene presionado {SUI_MODIFIER}"

M["Тёмная Скорбь"] = "Shadowmourne"

M["ui.angle_a2de2790"] = "Ángulo"

M["ui.delete_be99b136"] = "Eliminar"

M["Удалить выбранный профиль?"] = "¿Eliminar el perfil seleccionado?"

M["Удалить неиспользуемый профиль."] = "Eliminar un perfil no usado."

M["ui.hold_this_keybind_to_open_the_wheel_release_to_c_f6a076a3"] = "Mantenga presionada esta combinación de teclas para abrir la rueda. Suelte para cerrar."

M["Уникальный экипируемый"] = "Único equipado"

M["ui.control_a4bba03c"] = "Control"

M["ui.manage_addon_buttons_8ac66e94"] = "Administrar botones de complementos"

M["ui.manage_via_sarychui_ae8c3a6e"] = "Administrar a través de SarychUI"

M["ui.class_color_mentions_bffe31dd"] = "Menciones con color de clase"

M["Уровень 10"] = "Nivel 10"

M["Уровень 80"] = "Nivel 80"

M["Уровень предмета 284"] = "Nivel de objeto 284"

M["Утилиты"] = "Utilidades"

M["ui.error_filter_92f36794"] = "Filtro de errores"

M["Фильтр сообщений"] = "Filtro de mensajes"

M["ui.filter_system_messages_configure_combat_text_and_046c5f0c"] = "Filtra mensajes del sistema, configura texto de combate y notificaciones de juegos."

M["ui.focus_1913a1d2"] = "Foco"

M["ui.background_textures_786ebba2"] = "Texturas de fondo"

M["Фраза "] = "Frase "

M["Фраза 1"] = "Frase 1"

M["Фраза 2"] = "Frase 2"

M["Фраза 3"] = "Frase 3"

M["Фраза 4"] = "Frase 4"

M["Фраза 5"] = "Frase 5"

M["Фраза 6"] = "Frase 6"

M["Фраза 7"] = "Frase 7"

M["Фраза 8"] = "Frase 8"

M["Фрейм игрока"] = "Marco del jugador"

M["Фрейм фокуса"] = "Marco del foco"

M["Фрейм цели"] = "Marco del objetivo"

M["ui.frames_ce7f103c"] = "Marcos"

M["Фреймы боссов"] = "Marcos de jefes"

M["Цвет для затемнения текстур интерфейса"] = "Color para oscurecer las texturas de la interfaz."

M["ui.class_color_for_health_bar_820c8c62"] = "Color de clase para la barra de salud."

M["ui.texture_color_26df450e"] = "Color de textura"

M["ui.target_1d6ae787"] = "Objetivo"

M["ui.center_growth_amount_871488ab"] = "Centro: cantidad de crecimiento"

M["ui.center_growth_cap_00f9051e"] = "Centro: límite de crecimiento"

M["ui.center_height_offset_4deb8b88"] = "Centro: compensación de altura"

M["ui.center_width_offset_3479d255"] = "Centro: desplazamiento de ancho"

M["ui.chat_917bb522"] = "Chat"

M["ui.numeric_item_id_from_the_link_item_12345_f7bfcea7"] = "ID de artículo numérico del enlace (item:12345:...)"

M["Шаттрат"] = "Shattrath"

M["ui.width_px_3ae76a52"] = "Ancho (px)"

M["ui.icon_width_e88f3662"] = "Ancho del icono"

M["ui.player_ability_rectangular_icon_width_ea8c7801"] = "Ancho del icono rectangular de habilidad del jugador"

M["ui.font_23997845"] = "Fuente"

M["Шрифт сумки"] = "Fuente de bolsas"

M["Штормград"] = "Ventormenta"

M["Экзодар"] = "El Exodar"

M["ui.interface_elements_3a0c9ba0"] = "Elementos de la interfaz"

M["ui.emoji_4cf89150"] = "Emoji"

M["конфликты"] = "conflictos"

M["концентрации"] = "concentración"

M["концентрация"] = "concentración"

M["мана"] = "maná"

M["маны"] = "maná"

M["ресурса"] = "recurso"

M["рун"] = "runas"

M["руны"] = "runas"

M["сила рун"] = "poder rúnico"

M["силы рун"] = "poder rúnico"

M["статус"] = "estado"

M["счастье"] = "felicidad"

M["счастья"] = "felicidad"

M["текст (число)"] = "texto (número)"

M["фокуса"] = "foco"

M["фокусе"] = "foco"

M["цели"] = "objetivo"

M["через (%d+) минут"] = "en (%d+) minutos"

M["через (%d+) секунд"] = "en (%d+) segundos"

M["через минуту"] = "en un minuto"

M["энергии"] = "energía"

M["энергия"] = "energía"

M["ярости"] = "ira"

M["ярость"] = "ira"

M["|TInterface\\OPTIONSFRAME\\UI-OptionsFrame-NewFeatureIcon.blp:16:16:0:0|t Язык интерфейса"] = "|TInterface\\OPTIONSFRAME\\UI-OptionsFrame-NewFeatureIcon.blp:16:16:0:0|t Idioma de la interfaz"

M["Язык настроек SarychUI. Не зависит от языка клиента WoW. После смены потребуется /reload."] = "Idioma de las opciones de SarychUI. Independiente del idioma del cliente de WoW. Requiere /reload tras el cambio."

M["Язык интерфейса изменён.\n\nДля применения выполните перезагрузку интерфейса."] = "Idioma de la interfaz cambiado.\n\nRecarga la UI para aplicar."

M["Язык настроек SarychUI. Не зависит от языка клиента WoW. Применяется сразу."] = "Idioma de las opciones de SarychUI. Independiente del idioma del cliente de WoW. Se aplica al instante."

M["ui.cffffd700note_r_applying_this_requires_a_ui_relo_a728615e"] = "|cFFFFD700Nota:|r La aplicación de esto requiere una recarga de la interfaz de usuario."

M["|cffff0000Внимание:|r установлен полный |cff1784d1ElvUI|r - встроенная ElvUI-сумка будет отключена."] = "|cffff0000Atención:|r Hay un |cff1784d1ElvUI|r completo instalado - el módulo de bolsas ElvUI integrado se desactivará."

M["|cffff0000Внимание:|r обнаружена standalone-версия Postal. Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Atención:|r Se detectó una versión independiente de Postal. Desactívela en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1Mapster|r - иначе встроенный модуль не запустится."] = "|cffff0000Atención:|r Desactive el addon separado |cff1784d1Mapster|r - de lo contrario el módulo integrado no se iniciará."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1WDM|r - иначе встроенный модуль не запустится."] = "|cffff0000Atención:|r Desactive el addon separado |cff1784d1WDM|r - de lo contrario el módulo integrado no se iniciará."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1!Astrolabe|r - иначе встроенная библиотека не запустится."] = "|cffff0000Atención:|r Desactive el addon separado |cff1784d1!Astrolabe|r - de lo contrario la biblioteca integrado no se iniciará."

M["|cffff0000Внимание:|r отключите отдельный аддон |cff1784d1ElvUI_NamePlates_Standalone|r - иначе встроенный модуль не запустится."] = "|cffff0000Atención:|r Desactive el addon separado |cff1784d1ElvUI_NamePlates_Standalone|r - de lo contrario el módulo integrado no se iniciará."

M["|cFFFFD700Внимание:|r После применения потребуется перезагрузка интерфейса. Для настроек графики требуется полный перезапуск игры."] = "|cFFFFD700Nota:|r La aplicación de esto requiere una recarga de la interfaz de usuario. Los ajustes gráficos requieren un reinicio completo del juego."

M["Применить рекомендованные настройки графики"] = "Aplicar ajustes gráficos recomendados"

M["Рекомендуемая графика (цель 2K / 240 Hz). Если монитор слабее - возьмётся его максимум разрешения и герцовки."] = "Gráficos recomendados (objetivo 2K / 240 Hz). Si el monitor es inferior, se usará su resolución y frecuencia máximas."

M["Применить QoL-настройки Blizzard."] = "Aplicar ajustes de QoL de Blizzard."

M["Применить быстрые настройки Blizzard?\n\nПосле применения потребуется перезагрузка интерфейса (/reload)."] = "¿Aplicar ajustes rápidos de Blizzard?\n\nTras aplicar hará falta recargar la interfaz (/reload)."

M["Применить рекомендованные настройки графики?\n\nТребуется полный перезапуск игры (не только /reload).\nЕсли монитор не тянет 2K/240 Hz - будет выставлено максимальное доступное разрешение и герцовка."] = "¿Aplicar ajustes gráficos recomendados?\n\nSe requiere un reinicio completo del juego (no solo /reload).\nSi el monitor no admite 2K/240 Hz, se usará la resolución y frecuencia máximas disponibles."

M["Нужен полный перезапуск игры."] = "Se requiere un reinicio completo del juego."

M["Рекомендованная графика"] = "Gráficos recomendados"

M["Уже совпадает с целевыми значениями."] = "Ya coincide con los valores objetivo."

M["Рекомендованные настройки графики применены!\n\nТребуется полный перезапуск игры (закрыть клиент и запустить снова).\nВыбрано: %s @ %s Hz."] = "¡Ajustes gráficos recomendados aplicados!\n\nSe requiere un reinicio completo del juego (cierra el cliente y vuelve a abrirlo).\nSeleccionado: %s @ %s Hz."

M["Портреты"] = "Retratos"

M["Использовать иконки класса вместо портретов"] = "Usar iconos de clase en lugar de retratos"

M["Для игроков показывает круглую иконку класса вместо портрета. На мобах и NPC не действует (как цвет полосы HP по классу)."] = "Para jugadores, muestra un icono de clase circular en lugar del retrato. No afecta a monstruos ni PNJ (igual que las barras de salud por color de clase)."

M["ui.class_icon_on_the_cffffd700player_r_frame_0361e0b9"] = "Icono de clase en el marco del |cFFFFD700jugador|r"

M["Заменять портрет на фрейме игрока иконкой класса. Доступно только при включённых иконках класса вместо портретов."] = "Sustituye el retrato del marco del jugador por un icono de clase. Solo disponible si están activados los iconos de clase en lugar de retratos."

M["Индикаторы"] = "Indicadores"

M["Иконка класса / специализации"] = "Icono de clase / especialización"

M["Круглая иконка вместо портрета на фреймах игрока, цели и фокуса. Специализация определяется по талантам (у других игроков - через осмотр, нужна дистанция осмотра)."] = "Icono circular en lugar del retrato en los marcos del jugador, objetivo y foco. La especialización se lee de los talentos (en otros jugadores, inspeccionándolos, deben estar a distancia de inspección)."

M["Иконка класса / специализации вместо портрета"] = "Icono de clase / especialización en lugar del retrato"

M["Для игроков показывает круглую иконку вместо портрета. На мобах и NPC не действует (как цвет полосы HP по классу)."] = "Para jugadores, muestra un icono circular en lugar del retrato. No afecta a monstruos ni PNJ (igual que las barras de salud por color de clase)."

M["Вид иконки (портрет и кружок уровня).\n|cFFFFD700Иконка класса|r - круглая иконка класса.\n|cFFFFD700Иконка специализации|r - иконка таланта; пока специализация неизвестна, показывается иконка класса.\n|cFFFFD700Класс со значком специализации|r - иконка класса и маленькая иконка специализации в углу (в кружке уровня - просто иконка класса)."] = "Aspecto del icono (retrato e insignia de nivel).\n|cFFFFD700Icono de clase|r - icono de clase circular.\n|cFFFFD700Icono de especialización|r - icono del árbol de talentos; mientras la especialización se desconoce, se muestra el icono de clase.\n|cFFFFD700Clase con insignia de especialización|r - icono de clase con un pequeño icono de especialización en la esquina (en la insignia de nivel es solo el icono de clase)."

M["Иконка класса"] = "Icono de clase"

M["Иконка специализации"] = "Icono de especialización"

M["Класс со значком специализации"] = "Clase con insignia de especialización"

M["Заменять портрет на фрейме игрока иконкой. Доступно только при включённой замене портретов."] = "Sustituye el retrato del marco del jugador por el icono. Solo disponible si la sustitución de retratos está activada."

M["Иконка класса у уровня"] = "Icono de clase junto al nivel"

M["ui.portrait_changes_6f93c307"] = "Cambio de retratos"

M["ui.class_spec_icon_instead_of_the_portrait_or_a_cla_b2df8ae9"] = "Icono de clase / especialización en lugar del retrato, o un icono de clase junto a la insignia de nivel. Solo jugadores; monstruos y PNJ no se ven afectados.\n\nEl icono junto al nivel se añadió a petición de: Elamaunt"

M["ui.changes_the_portrait_to_a_class_spec_icon_or_sho_7cbbb711"] = "Cambia el retrato por un icono de clase / especialización (o muestra un icono de clase junto al nivel) en los marcos del jugador, objetivo y foco. El aspecto se elige abajo."

M["ui.cffffd700class_icon_r_round_class_icon_instead_o_9e362fd5"] = "|cFFFFD700Icono de clase|r - icono de clase circular en lugar del retrato.\n|cFFFFD700Icono de especialización|r - icono del árbol de talentos; mientras la especialización se desconoce, se muestra el icono de clase.\n|cFFFFD700Clase con insignia de especialización|r - icono de clase con una pequeña insignia de especialización en la esquina del retrato.\n|cFFFFD700Mostrar el icono de clase por separado|r - el retrato no cambia, el icono de clase se coloca junto al nivel.\n|cFFFFD700Mostrar el icono de clase en lugar del nivel|r - icono de clase en lugar del número de nivel."

M["ui.3d_portraits_d165af74"] = "Retratos 3D"

M["ui.animated_3d_models_instead_of_portraits_on_all_f_c872f9a5"] = "Modelos 3D animados en lugar de los retratos en todos los marcos: jugador, objetivo, foco, mascota y grupo. Funciona con todos, también monstruos y PNJ. Fuera de la vista se muestra el retrato normal (o el icono de clase, si está activado abajo)."

M["Показывать отдельно иконку класса"] = "Mostrar el icono de clase por separado"

M["Показывать иконку класса вместо уровня"] = "Mostrar el icono de clase en lugar del nivel"

M["ui.change_the_portrait_on_the_player_frame_if_off_t_31986cd4"] = "Cambiar el retrato del marco del jugador. Si está desactivado, solo afecta al objetivo y al foco."

M["ui.show_the_class_icon_on_the_player_frame_if_off_t_6032551b"] = "Mostrar el icono de clase en el marco del jugador. Si está desactivado, solo afecta al objetivo y al foco."

M["ui.only_at_max_level_2d422377"] = "Solo al nivel máximo"

M["ui.replace_the_level_with_the_class_icon_only_for_m_c92e9e65"] = "Sustituir el nivel por el icono de clase solo en personajes de nivel máximo."

M["ui.micro_menu_button_textures_position_and_size_sta_9fb84928"] = "Texturas de los botones del micromenú. La posición y el tamaño no cambian."

M["Dragonflight"] = "Dragonflight"

M["Для применения внешнего вида микроменю требуется перезагрузка интерфейса."] = "Aplicar el aspecto del micromenú requiere recargar la interfaz."

M["ui.hide_latency_indicator_when_network_is_green_587322e2"] = "Ocultar el indicador de latencia cuando la red esté verde"

M["ui.hides_the_latency_pip_on_the_menu_button_while_p_7794ebb0"] = "Oculta el indicador de latencia del botón de menú mientras el ping sea verde. Lo muestra en amarillo o rojo. Solo para el aspecto Dragonflight."

-- Bags: layout / slot font / footer (SarychUI Bags)

M["ui.bottom_row_4e95ca0d"] = "Fila inferior"

M["ui.slot_font_46a487aa"] = "Fuente de ranuras"

M["ui.show_item_levels_6649107d"] = "Mostrar nivel de objeto"

M["ui.outline_8159d13a"] = "Contorno"

M["ui.shadow_x_4c4bf6e2"] = "Sombra X"

M["ui.shadow_y_f6fb3086"] = "Sombra Y"

M["ui.money_icons_d6c88c45"] = "Iconos de dinero"

M["ui.currency_icons_208a9b14"] = "Iconos de moneda"

M["ui.font_size_9f9d637d"] = "Tamano de fuente"

M["Нет"] = "Ninguno"

M["ui.money_and_tracked_currencies_at_the_bottom_of_th_63f40670"] = "Dinero y monedas rastreadas en la parte inferior de la ventana de bolsas."

M["ui.font_outline_and_shadow_for_stack_and_item_level_6aa3f4b8"] = "Fuente, contorno y sombra solo para stacks y nivel de objeto."

M["ui.font_for_stack_and_item_level_text_on_slots_135e8952"] = "Fuente del texto de stacks y nivel de objeto en las ranuras."

M["ui.layout_5d6e8294"] = "Disposicion"

M["ui.slots_per_row_bags_9ab1c606"] = "Ranuras por fila (bolsas)"

M["ui.slots_per_row_bank_ddcd9b19"] = "Ranuras por fila (banco)"

M["ui.number_of_slots_in_one_row_of_the_bag_window_win_9bd13c84"] = "Numero de ranuras por fila en la ventana de bolsas. La altura se ajusta sola."

M["ui.number_of_slots_in_one_row_of_the_bank_window_wi_6e0811a8"] = "Numero de ranuras por fila en la ventana del banco. La altura se ajusta sola."

M["Режим сумок: классические, SarychUI сумка или Baud Bag"] = "Modo de bolsas: clasicas, bolsa SarychUI o Baud Bag"

M["Классические сумки WoW, SarychUI сумка или Baud Bag. Требуется /reload."] = "Bolsas clasicas de WoW, bolsa SarychUI o Baud Bag. Requiere /reload."

M["Открыть настройки SarychUI сумки."] = "Abrir ajustes de la bolsa SarychUI."

M["ui.sarychui_bag_6f4d87f0"] = "Bolsa SarychUI"

M["|cFFFFD700Пометка:|r Панель сканирует все вкладки Item Shop (включая вложенные) и собирает базу itemID. Возьмите All start items в цель, нажмите Старт и кликайте NPC, пока скан не завершится. Стоп — обычное поведение. Готовая база — во вкладке «База данных»."] = "|cFFFFD700Nota:|r El panel recorre todas las pestañas de Item Shop (incluidas las anidadas) y crea una base de itemID. Seleccione All start items, pulse Inicio y haga clic en el NPC hasta que termine el escaneo. Stop vuelve al comportamiento normal. La base lista está en la pestaña Base de datos."

M["Сформировать базу данных"] = "Crear base de datos"

M["Сформировать новую базу данных"] = "Crear una base nueva"

M["Показывает панель скана: цель, Старт/Стоп, прогресс вкладок. Пока Старт включён, аддон обходит Item Shop и сохраняет itemID. Стоп ничего не меняет."] = "Muestra el panel de escaneo: objetivo, Inicio/Stop, progreso de pestañas. Con Inicio activo, el addon recorre Item Shop y guarda itemID. Stop no cambia el gossip."

M["База Item Shop"] = "Base de Item Shop"

M["Очистить базу"] = "Borrar base"

M["Быстрая закупка"] = "Compra rápida"

M["Чарки, глифы и сокеты"] = "Encantamientos, glifos y ranuras"

M["Временный блок подготовки экипировки. Сейчас он по очереди предлагает изучить найденные в сумках символы."] = "Bloque temporal de preparación del equipo. Por ahora, ofrece uno por uno los glifos encontrados en las bolsas."

M["Изучить символы"] = "Aprender glifos"

M["Ищет заданные символы в сумках и запускает их последовательное изучение."] = "Busca los glifos indicados en las bolsas e inicia su aprendizaje en secuencia."

M["Заданные символы не найдены в сумках"] = "No se encontraron los glifos indicados en las bolsas"

M["Найдено символов: %d. Нажимайте «Изучить» для каждого предмета."] = "Se encontraron %d glifos. Pulsa Aprender para cada objeto."

M["Обработка символов завершена"] = "Procesamiento de glifos completado"

M["Временный блок подготовки: символы, маунт из сумки и чарка на надетый шлем."] = "Bloque temporal de preparación: glifos, una montura de las bolsas y un encantamiento para el casco equipado."

M["Начать подготовку"] = "Iniciar preparación"

M["Последовательно обрабатывает символы и маунта, затем предлагает наложить чарку 44075 сразу на надетый шлем."] = "Procesa los glifos y la montura en secuencia y luego ofrece aplicar el encantamiento 44075 directamente al casco equipado."

M["Наложить чарку на шлем"] = "Encantar el casco"

M["Чарка на голову"] = "Encantamiento de cabeza"

M["Нажмите, чтобы наложить чарку на показанный шлем"] = "Pulsa para aplicar el encantamiento al casco mostrado"

M["Не надет шлем — чарка 44075 пропущена"] = "No hay ningún casco equipado: se omitió el encantamiento 44075"

M["Чарка 44075 готова: нажмите кнопку со шлемом"] = "El encantamiento 44075 está listo: pulsa el botón del casco"

M["Чарка на голову наложена"] = "Encantamiento de cabeza aplicado"

M["Чарка на голову не была использована"] = "No se utilizó el encantamiento de cabeza"

M["Предметы подготовки не найдены в сумках"] = "No se encontraron objetos de preparación en las bolsas"

M["Подготовка: символов %d, маунт %s, чарка головы %s."] = "Preparación: %d glifos, montura %s, encantamiento de cabeza %s."

M["есть"] = "sí"

M["нет"] = "no"

M["Временный блок подготовки: символы, маунт и чарки на надетые предметы."] = "Bloque temporal de preparación: glifos, una montura y encantamientos para objetos equipados."

M["Последовательно обрабатывает символы и маунта, затем показывает каждый зачаровываемый предмет в мини-окне."] = "Procesa los glifos y la montura en secuencia y luego muestra en la ventana pequeña cada objeto que se va a encantar."

M["Подготовка: символов %d, маунт %s, чарок %d."] = "Preparación: %d glifos, montura %s, %d encantamientos."

M["плащ"] = "espalda"

M["пояс"] = "cintura"

M["Временный блок подготовки: символы, маунт, чарки и самоцветы для шлема."] = "Bloque temporal de preparación: glifos, una montura, encantamientos y gemas para el casco."

M["Последовательно обрабатывает символы и маунта, чарует надетые предметы и вставляет два самоцвета в шлем."] = "Procesa los glifos y la montura, encanta los objetos equipados e inserta dos gemas en el casco."

M["Открыть гнёзда шлема"] = "Abrir ranuras del casco"

M["Нажмите, чтобы открыть гнёзда показанного шлема"] = "Pulsa para abrir las ranuras del casco mostrado"

M["Не удалось открыть гнёзда шлема"] = "No se pudieron abrir las ranuras del casco"

M["Не надет шлем — установка самоцветов пропущена"] = "No hay ningún casco equipado: se omitió la inserción de gemas"

M["Самоцветы для шлема готовы"] = "Las gemas del casco están listas"

M["Самоцветы вставлены в шлем"] = "Gemas insertadas en el casco"

M["жёлтое гнездо"] = "ranura amarilla"

M["Подготовка: символов %d, маунт %s, чарок %d, самоцветов %d."] = "Preparación: %d glifos, montura %s, %d encantamientos, %d gemas."

M["Временный блок подготовки: символы, маунт, чарки и самоцветы для экипировки."] = "Bloque temporal de preparación: glifos, una montura, encantamientos y gemas para el equipo."

M["Последовательно обрабатывает символы и маунта, чарует надетые предметы и вставляет самоцветы в экипировку."] = "Procesa los glifos y la montura, encanta los objetos equipados e inserta gemas en el equipo."

M["шлем"] = "casco"

M["синее гнездо"] = "ranura azul"

M["бесцветное гнездо"] = "ranura prismática"

M["Не удалось добавить гнездо — подойдите к наковальне и повторите"] = "No se pudo añadir la ranura: acércate a un yunque e inténtalo de nuevo"

M["Каст гнезда не завершён — проверьте наковальню и реагенты"] = "El lanzamiento de la ranura no terminó: comprueba el yunque y los componentes"

M["Заклинание гнезда не активировалось — проверьте профессию"] = "El hechizo de ranura no se activó: comprueba la profesión"

M["Каст гнезда не начался — подойдите к наковальне и повторите"] = "El lanzamiento de la ranura no comenzó: acércate a un yunque e inténtalo de nuevo"

M["Сканирует окно персонажа и сумки. «Что надето» — только экипировка со слотами."] = "Escanea la ventana del personaje y las bolsas. Lo equipado lista las ranuras por separado."

M["Собирает itemID экипировки отдельно от сумок и открывает окно для копирования."] = "Reúne los itemID del equipo aparte de las bolsas y abre la ventana para copiar."

M["Только надетые предметы: слот, itemID, INVTYPE. Чтобы потом надевать купленное в быстрый старт."] = "Solo lo equipado: ranura, itemID, INVTYPE. Para equipar lo comprado en Inicio rápido después."

M["Персонаж и сумки"] = "Personaje y bolsas"

M["Экипировка"] = "Equipo"

M["Содержимое сумок"] = "Contenido de bolsas"

M["Персонаж"] = "Personaje"

M["Боеприпасы"] = "Munición"

M["Покупка %s у All start items."] = "Comprar %s a All start items."

M["Покупка %dx %s у All start items."] = "Comprar %dx %s a All start items."

M["Открывает панель закупки: цель, Старт, клик по NPC. Аддон дойдёт до вкладки предмета и купит его."] = "Abre el panel de compra: objetivo, Inicio, clic en el NPC. El addon abre la pestaña del objeto y lo compra."

M["Открывает панель закупки: цель, Старт, клик по NPC. Сначала сумки и надевание, затем остальные предметы по вкладкам."] = "Abre el panel de compra: objetivo, Inicio, clic en el NPC. Primero bolsas y equipo, luego el resto por pestaña."

M["Сначала сумки и надевание, затем остальные предметы. Старт на панели."] = "Primero bolsas y equipo, luego el resto. Pulse Inicio en el panel."

M["Сначала Плоский, Полеты, профессии и недокуп, затем сумки и остальное. Старт на панели."] = "Primero Plano, Vuelos, profesiones y lo que faltaba, luego bolsas y el resto. Pulse Inicio en el panel."

M["Старт применяет таланты Bonjourepta. Затем: обучение, полёты, оружие, профессии, All start items и Рос'слай."] = "Inicio aplica los talentos Bonjourepta. Después: entrenamiento de clase, vuelo, armas, profesiones, All start items y Ros'slay."

M["Открывает панель закупки. Кнопка Старт применяет таланты Bonjourepta и запускает маршрут NPC."] = "Abre el panel de compra. Inicio aplica los talentos Bonjourepta e inicia la ruta de NPC."

M["Первый открытый NPC — нужный. Затем ещё 3, всего 4. В чат: id, имя и какие окна."] = "El primer NPC que abra es el que necesitamos. Luego 3 más, 4 en total. El chat muestra id, nombre y ventanas."

M["Слушает открытие NPC. Первый — нужный, потом ещё 3."] = "Escucha al abrir NPCs. El primero es el necesario, luego 3 más."

M["Тест: откройте нужного NPC, затем ещё 3. Всего 4."] = "Prueba: abra el NPC necesario y luego 3 más. 4 en total."

M["Уже 4 моба. Стоп."] = "Ya hay 4 NPCs. Parando."

M["Тест готов: 4 моба"] = "Prueba lista: 4 NPCs"

M["Купить предмет у All start items? Текущая база не изменится."] = "¿Comprar el objeto a All start items? La base actual no cambia."

M["Надеваю"] = "Equipando"

M["Надето"] = "Equipado"

M["Не удалось надеть"] = "No se pudo equipar"

M["Использую"] = "Usando"

M["Выйдите из боя, чтобы использовать предмет"] = "Salga de combate para usar el objeto"

M["пропуск"] = "salto"

M["Печать базы в чат"] = "Imprimir base en el chat"

M["Печатает дерево вкладок и itemID — можно скопировать из чата."] = "Imprime el árbol de pestañas e itemID para copiarlo del chat."

M["скан"] = "escaneo"

M["вкладок"] = "pestañas"

M["вложенная вкладка"] = "pestaña anidada"

M["Метка"] = "Marcado"

M["Нет UnitID для метки"] = "Sin UnitID para la marca"

M["По умолчанию"] = "Predeterminado"

M["веду к Start Sets"] = "yendo a Start Sets"

M["открываю Start Sets"] = "abriendo Start Sets"

M["открываю Item Shop"] = "abriendo Item Shop"

M["Start Sets открыт"] = "Start Sets está abierto"

M["Start Sets: страница gossip"] = "Start Sets: página de gossip"

M["Start Sets не открылся"] = "Start Sets no se abrió"

M["Не успел открыть Start Sets"] = "Tiempo agotado al abrir Start Sets"

M["Bonjourepta: Быстрый старт"] = "Bonjourepta: Inicio rápido"

M["Продолжить"] = "Continuar"

SarychUI.RegisterUIMap("esES", M)

end



do

-- Extra UI string map: Russian source -> esES (options pass)

local M = {}

M[" - текст"] = " - texto"

M[" - эмоция"] = " - emoción"

M[" Запустите: |cff00ff00/sui perfoptions|r, подождите ~0.5 с, затем |cff00ff00/sui perfoptions summary|r"] = " Ejecute: |cff00ff00/sui perfoptions|r, espere ~0.5 s y luego |cff00ff00/sui perfoptions summary|r"

M[" Сарыч / WotLK 3.3.5 / "] = " Sarych / WotLK 3.3.5 / "

M[" не найдено"] = " no encontrado"

M[" уже в списке."] = " ya está en la lista."

M[", тип: "] = ", tipo: "

M["...и ещё %d"] = "...y %d más"

M[": |cff00ff00Активен (авто)|r"] = ": |cff00ff00Activo (auto)|r"

M[": |cff00ff00Активен|r"] = ": |cff00ff00Activo|r"

M[": |cff808080не загружен|r"] = ": |cff808080no cargado|r"

M[": |cffff8800Неактивен|r"] = ": |cffff8800Inactivo|r"

M["Ctrl+Enter|r: Авто"] = "Ctrl+Enter|r: Auto"

M["Ctrl+Shift+Enter|r: Крик"] = "Ctrl+Shift+Enter|r: Gritar"

M["ElvUI - встроенные nameplates ElvUI. Стандартный внешний вид - стандартные индикаторы Blizzard."] = "ElvUI: nameplates integrados de ElvUI. Classic WoW: indicadores estándar de Blizzard."

M["ElvUI индикаторы"] = "Indicadores ElvUI"

M["FCT: ауры"] = "FCT: auras"

M["FCT: вход в бой"] = "FCT: entrar en combate"

M["FCT: лечение"] = "FCT: sanación"

M["FCT: лечение союзников"] = "FCT: sanación de aliados"

M["FCT: мало маны/здоровья"] = "FCT: maná/salud bajos"

M["FCT: механики заклинаний"] = "FCT: mecánicas de hechizos"

M["FCT: механики на других"] = "FCT: mecánicas en otros"

M["FCT: периодическая энергия"] = "FCT: energía periódica"

M["FCT: периодический урон"] = "FCT: daño periódico"

M["FCT: проки"] = "FCT: procs"

M["FCT: репутация"] = "FCT: reputación"

M["FCT: серия приёмов"] = "FCT: puntos de combo"

M["FCT: снижение урона"] = "FCT: reducción de daño"

M["FCT: уклонение/парирование"] = "FCT: esquivar/parar"

M["FCT: урон питомца"] = "FCT: daño de mascota"

M["FCT: урон цели"] = "FCT: daño al objetivo"

M["FCT: честь"] = "FCT: honor"

M["FCT: энергия"] = "FCT: energía"

M["PVP-титул у игрока"] = "Título JcJ del jugador"

M["Shift+Enter|r: Сказать"] = "Shift+Enter|r: Hablar"

M["[Поиск]"] = "[Buscar]"

M["|TInterface\\CHATFRAME\\ChatFrameTab:16:32:0:0|t Изменить внешний вид вкладок чата"] = "|TInterface\\CHATFRAME\\ChatFrameTab:16:32:0:0|t Cambiar el aspecto de las pestañas de chat"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-BattleBro-Up:15.3:15.3:0:0|t Скрыть кнопку друзей"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-BattleBro-Up:15.3:15.3:0:0|t Ocultar botón de amigos"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-Chat-Up:15.3:15.3:0:0|t Скрыть кнопку общения"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-Chat-Up:15.3:15.3:0:0|t Ocultar botón social"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollEnd-Up:18:18:0:0|t Скрыть стрелку перемещения в конец"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollEnd-Up:18:18:0:0|t Ocultar flecha al final"

M["|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollUp-Up:18:18:0:0|t Скрыть стрелки вверх и вниз"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollUp-Up:18:18:0:0|t Ocultar flechas arriba/abajo"

M["|cFFFFD700Благодарности:|r Hannahmckay, Dismoral (Евгений), gluconaft, Vuren, rtr_"] = "|cFFFFD700Agradecimientos:|r Hannahmckay, Dismoral (Евгений), gluconaft, Vuren, rtr_"

M["ui.cffffd700warning_r_changing_the_map_type_require_73d49306"] = "|cFFFFD700Atención:|r Tras cambiar el tipo de mapa hay que recargar la interfaz."

M["|cFFFFD700Пометка:|r Модуль разработан благодаря предложению |cff1784d1Hannahmckay|r обратить внимание на Leatrix Maps 3.3.5 от 5Buttons.\n\nSarychUI Maps объединяет идеи и возможности Mapster, Leatrix Maps и WDM в единой реализации для SarychUI."] = "|cFFFFD700Nota:|r Este módulo se hizo después de que |cff1784d1Hannahmckay|r sugiriera revisar Leatrix Maps 3.3.5 de 5Buttons.\n\nSarychUI Maps combina ideas y funciones de Mapster, Leatrix Maps y WDM en una sola implementación para SarychUI."

M["ui.cff808080elvui_nameplates_are_dynamic_they_can_g_ee549964"] = "|cff808080Los indicadores ElvUI son dinámicos: pueden crecer y encogerse.\nLos deslizadores de arriba fijan la posición base. Aquí hay un desplazamiento extra según ancho/alto.\nActive el grupo necesario y ponga el factor != 0; si no, no habrá desplazamiento.|r"

M["ui.cff808080when_an_elvui_nameplate_grows_target_et_f32196aa"] = "|cff808080Cuando un indicador ElvUI crece (objetivo, etc.), los iconos centrales (control/lanzamiento) también crecen.\n* «Cuánto crecen»: fuerza (1.0 ~= como el propio indicador).\n* «Límite de crecimiento»: tope, p. ej. 0.20 = no más de +20%.|r"

M["|cff808080Модуль совместимости не загружен|r"] = "|cff808080El módulo de compatibilidad no está cargado|r"

M["|cff888888Кнопки не найдены. Нажмите «Обновить список кнопок».|r"] = "|cff888888No se encontraron botones. Pulse «Actualizar lista de botones».|r"

M["|cffffd200SarychUI Chat:|r Фильтр добавлен: "] = "|cffffd200SarychUI Chat:|r Filtro añadido: "

M["|cffffd200SarychUI Chat:|r Фильтр удален: "] = "|cffffd200SarychUI Chat:|r Filtro eliminado: "

M["|cffffd200SarychUI Chat:|r Фильтр уже существует: "] = "|cffffd200SarychUI Chat:|r El filtro ya existe: "

M["|cffffd200SarychUI:|r OptionsCore не загружен."] = "|cffffd200SarychUI:|r OptionsCore no está cargado."

M["|cffffd200SarychUI:|r |cff00ff00 AwesomeWotlk поддержка включена. Установлено nameplateDistance = 42"] = "|cffffd200SarychUI:|r |cff00ff00 Soporte de AwesomeWotlk activado. nameplateDistance = 42"

M["|cffffd200SarychUI:|r |cff00ff00 Заклинание добавлено: "] = "|cffffd200SarychUI:|r |cff00ff00 Hechizo añadido: "

M["|cffffd200SarychUI:|r |cff00ff00 Заклинание удалено: "] = "|cffffd200SarychUI:|r |cff00ff00 Hechizo eliminado: "

M["|cffffd200SarychUI:|r |cff00ff00 Тестовый режим включен"] = "|cffffd200SarychUI:|r |cff00ff00 Modo de prueba activado"

M["|cffffd200SarychUI:|r |cff00ff00 Тестовый режим выключен"] = "|cffffd200SarychUI:|r |cff00ff00 Modo de prueba desactivado"

M["|cffffd200SarychUI:|r |cffff0000 CVar 'nameplateDistance' не найден. Убедитесь, что используете AwesomeWotlk."] = "|cffffd200SarychUI:|r |cffff0000 No se encontró el CVar 'nameplateDistance'. Asegúrese de usar AwesomeWotlk."

M["|cffffd200SarychUI:|r |cffff0000 Заклинание с ID "] = "|cffffd200SarychUI:|r |cffff0000 Hechizo con ID "

M["|cffffd200SarychUI:|r |cffff0000 Неверный ID заклинания"] = "|cffffd200SarychUI:|r |cffff0000 ID de hechizo no válido"

M["|cffffd200SarychUI:|r |cffff0000 Ошибка: "] = "|cffffd200SarychUI:|r |cffff0000 Error: "

M["|cffffd200SarychUI:|r Быстрые настройки применены."] = "|cffffd200SarychUI:|r Ajustes rápidos aplicados."

M["|cffffd200SarychUI:|r Графика применена (%s @ %s Hz). Нужен полный перезапуск игры."] = "|cffffd200SarychUI:|r Gráficos aplicados (%s @ %s Hz). Se requiere un reinicio completo del juego."

M["Авто"] = "Auto"

M["Автолут"] = "Botín automático"

M["Автоматизация различных игровых действий"] = "Automatización de varias acciones del juego"

M["Автообновление заданий"] = "Actualización automática de misiones"

M["Автор: "] = "Autor: "

M["Агрессивный"] = "Agresivo"

M["ui.alternate_layout_on_the_right_b005c4ef"] = "Disposición alternativa a la derecha"

M["ui.auras_per_row_dc3844a7"] = "Auras por fila"

M["Безопасный"] = "Seguro"

M["Блики (specular)"] = "Brillos (specular)"

M["Блок изменения размера окна"] = "Bloquear tamaño de ventana"

M["Большой фрейм фокуса"] = "Marco de foco a tamaño completo"

M["Быстрые настройки"] = "Ajustes rápidos"

M["Быстрые настройки применены!\n\nДля полного применения изменений рекомендуется выполнить перезагрузку интерфейса."] = "¡Ajustes rápidos aplicados!\n\nRecargue la interfaz para aplicar los cambios por completo."

M["ui.colors_player_names_by_class_on_the_battleground_7bf9a828"] = "Colorea los nombres de los jugadores por clase en la tabla del campo de batalla."

M["Варианты: NONE, OUTLINE, THICKOUTLINE, MONOCHROMEOUTLINE"] = "Opciones: NONE, OUTLINE, THICKOUTLINE, MONOCHROMEOUTLINE"

M["Введите корректный itemID."] = "Introduzca un itemID válido."

M["Введите текст исключения."] = "Introduzca el texto de excepción."

M["Версия: "] = "Versión: "

M["ui.vertical_offset_relative_to_the_dragonflight_lay_06910402"] = "Vertical respecto al diseño Dragonflight."

M["Вертикальное смещение текста дистанции."] = "Desplazamiento vertical del texto de distancia."

M["Вертикальное смещение тени текста."] = "Desplazamiento vertical de la sombra del texto."

M["Вкл"] = "Sí"

M["ui.enables_buff_and_debuff_size_sliders_on_target_a_94a592d2"] = "Activa los deslizadores de tamaño de beneficios y perjuicios en los marcos de objetivo y foco."

M["Включено"] = "Activado"

M["Включить алиасы команд на транслите (например: /куцдуф -> /reload)"] = "Activar alias de comandos en transliteración (por ejemplo: /куцдуф -> /reload)"

M["Включить анимации чата"] = "Activar animaciones de chat"

M["Включить быструю прокрутку при зажатом Shift"] = "Activar desplazamiento rápido al mantener Shift"

M["Включить быструю прокрутку чата при зажатой клавише Shift"] = "Activar el desplazamiento rápido del chat al mantener Shift"

M["Включить возможность копирования URL-адресов из чата"] = "Permitir copiar direcciones URL del chat"

M["Включить горячие клавиши чата"] = "Activar teclas rápidas de chat"

M["Включить или выключить сокращения названий каналов в чате"] = "Activar o desactivar nombres abreviados de canales en el chat"

M["Включить кастомную позицию окна подсказок"] = "Activar posición personalizada de la ventana de descripciones"

M["Включить кастомные анимации чата"] = "Activar animaciones de chat personalizadas"

M["Включить кастомный внешний вид вкладок чата"] = "Activar aspecto personalizado de pestañas de chat"

M["Включить копирование ссылок URL"] = "Activar copia de enlaces URL"

M["Включить отображение дистанции"] = "Activar visualización de distancia"

M["Включить панель чата |cFFFFD700ChatBar|r"] = "Activar la barra de chat |cFFFFD700ChatBar|r"

M["ui.enable_totem_support_c9a57b38"] = "Activar soporte de tótems"

M["Включить распознаватель транслита \"/куцдуф\" как \"/reload\""] = "Activar reconocedor de transliteración \"/куцдуф\" como \"/reload\""

M["Включить распознаватель транслита |cFFFFD700\"/куцдуф\"|r как |cFFFFD700\"/reload\"|r"] = "Activar reconocedor de transliteración |cFFFFD700\"/куцдуф\"|r como |cFFFFD700\"/reload\"|r"

M["Включить сокращения каналов"] = "Activar abreviaturas de canales"

M["Время видимости (сек)"] = "Tiempo visible (s)"

M["Все ранги заклинаний"] = "Todos los rangos de hechizos"

M["Вспышка края экрана"] = "Destello del borde de pantalla"

M["Всё уже применено - менять нечего."] = "Ya está todo aplicado: no hay nada que cambiar."

M["Вы уверены, что хотите удалить %s?"] = "¿Seguro que desea eliminar %s?"

M["Выберите, какую карту использовать."] = "Elija qué mapa usar."

M["Выбор системы индикаторов здоровья / nameplates."] = "Elija el sistema de indicadores de salud / nameplates."

M["Выбор типа карты"] = "Selección del tipo de mapa"

M["Выкл"] = "No"

M["Выключение модуля переключает карту на стандартную WoW и требует перезагрузки."] = "Desactivar el módulo cambia al mapa clásico de WoW y requiere recargar."

M["Выключено"] = "Desactivado"

M["ui.split_ammunition_separately_ac442b31"] = "Separar munición"

M["ui.move_food_and_recovery_to_the_bottom_row_41fa22c4"] = "Sacar comida y recuperación a la fila inferior"

M["ui.split_quest_items_separately_96a69a26"] = "Separar objetos de misión"

M["Гильдия"] = "Hermandad"

M["ui.horizontal_offset_relative_to_the_dragonflight_l_c3c32fd5"] = "Horizontal respecto al diseño Dragonflight (sin barras laterales; las barras se añaden solas)."

M["Горизонтальное смещение текста дистанции."] = "Desplazamiento horizontal del texto de distancia."

M["Горизонтальное смещение тени текста."] = "Desplazamiento horizontal de la sombra del texto."

M["Готовый баланс плавности и скорости очистки памяти."] = "Un equilibrio listo entre fluidez y velocidad de limpieza de memoria."

M["Граница шрифта"] = "Contorno de fuente"

M["ui.party_907efbd4"] = "Grupo"

M["Дальность в рейде"] = "Alcance en banda"

M["Дальность прорисовки"] = "Distancia de dibujado"

M["Дальность травы/земли"] = "Distancia de hierba/suelo"

M["ui.decorative_header_bar_from_the_quest_tracker_tex_bc9f1cf4"] = "Barra decorativa de título con la textura del rastreador de misiones (Dragonflight) en bolsa y banco."

M["ui.decorative_tracker_header_texture_dragonflight_o_edd5913b"] = "Textura decorativa de la cabecera del rastreador (solo Dragonflight)."

M["Делает арена фреймы полупрозрачными (50%), когда противник дальше 40 ярдов.\n\nРаботает только с AwesomeWotlk."] = "Hace los marcos de arena semitransparentes (50%) cuando el enemigo está a más de 40 yardas.\n\nSolo funciona con AwesomeWotlk."

M["Детали окружения"] = "Detalle del entorno"

M["Динамический ракурс"] = "Perspectiva dinámica"

M["Дистанция до неймплейта"] = "Distancia a la placa"

M["Дистанция камеры (factor)"] = "Distancia de cámara (factor)"

M["ui.distance_to_the_left_of_the_name_all_elvui_plate_ecc83eb9"] = "Muestra la distancia a la izquierda del nombre en las placas Blizzard y ElvUI. Al desactivarlo, usa la posición junto a la placa con desplazamientos X/Y. El anclaje al nombre ignora los desplazamientos. No afecta a tótems y mascotas mostrados como iconos."

M["ui.length_f3954de2"] = "Longitud"

M["Для включения модуля индикаторов здоровья требуется перезагрузка интерфейса."] = "Para activar el módulo de indicadores de salud hay que recargar la interfaz."

M["Для включения модуля карты требуется перезагрузка интерфейса."] = "Para activar el módulo de mapa hay que recargar la interfaz."

M["Для полного применения изменения типа индикаторов здоровья необходимо перезагрузить интерфейс."] = "Hay que recargar la interfaz para aplicar por completo el cambio de tipo de indicadores."

M["ui.for_elvui_totems_shown_as_an_icon_no_hp_bar_plac_b5af2a7f"] = "En tótems ElvUI mostrados como icono (sin barra de HP), poner la distancia a la izquierda del icono. Las placas normales de tótem no cambian."

M["ui.added_by_request_hannahmckay_c26de524"] = "Añadido a petición de: Hannahmckay"

M["Добавлено по просьбе: Elamaunt"] = "Añadido a petición de: Elamaunt"

M["ui.fraction_of_plate_height_added_to_the_vertical_o_ed36fe5d"] = "Fracción de la altura del indicador añadida al desplazamiento vertical de iconos del jugador. Solo funciona si «Facultades del jugador» está activo."

M["ui.fraction_of_plate_width_added_to_the_horizontal__d9247376"] = "Fracción del ancho del indicador añadida al desplazamiento horizontal de iconos del jugador. Solo funciona si «Facultades del jugador» está activo."

M["ui.extra_scale_for_category_header_text_1_the_size__221816f0"] = "Escala extra del texto de encabezados de categoría (1 = el tamaño de arriba)."

M["ui.food_drinks_and_health_or_mana_recovery_potions__bc686838"] = "Comida/bebida y pociones/frascos de salud o maná se muestran en una fila inferior aparte y se quitan visualmente de la cuadrícula principal."

M["ui.if_unchecked_the_default_color_is_used_usually_y_063d6364"] = "Si no está marcado, se usa el color predeterminado (normalmente amarillo)"

M["ui.if_checked_you_automatically_release_after_dying_104af709"] = "Si está marcado, saldrá del cuerpo automáticamente al morir en un campo de batalla.\n\nNo revivirá automáticamente si puede resucitarse (piedra de alma, reencarnación, etc.)."

M["Задержка перед показом вкладок чата"] = "Retraso antes de mostrar las pestañas de chat"

M["Задержка перед скрытием вкладок чата"] = "Retraso antes de ocultar las pestañas de chat"

M["Задержка показа вкладок (сек)"] = "Retraso al mostrar pestañas (s)"

M["Задержка скрытия вкладок (сек)"] = "Retraso al ocultar pestañas (s)"

M["Заклинания с более высоким приоритетом будут иметь приоритет независимо от длительности"] = "Los hechizos con mayor prioridad ganan independientemente de la duración"

M["ui.replaces_smileys_with_icons_in_speech_bubbles_ab_25bc65ae"] = "Sustituye emoticonos por iconos en los bocadillos sobre los personajes.\n\n|cffff8080Afecta al rendimiento:|r los bocadillos son marcos sin nombre ni eventos, así que hay que buscarlos sondeando WorldFrame varias veces por segundo. En zonas llenas carga la CPU. En el propio chat los emojis no tienen ese coste."

M["ui.replaces_the_default_colored_background_behind_n_a7385018"] = "Sustituye el fondo de color predeterminado detrás del nombre en los marcos."

M["Заменять имена на номер на неймплейтах"] = "Sustituir nombres por números en las placas"

M["Заменять иконки символов"] = "Reemplazar iconos de glifos"

M["Подменяет стандартные иконки символов в окне символов, сумках, у торговцев и в других окнах предметов на более наглядные."] = "Reemplaza los iconos de glifos predeterminados en el marco de glifos, bolsas, vendedores y otras vistas de objetos por iconos más claros."

M["Звуки угрозы"] = "Sonidos de amenaza"

M["Значение UI scale"] = "Valor de escala de UI"

M["Игровые подсказки"] = "Consejos del juego"

M["ui.change_auras_per_row_85ba23af"] = "Cambiar auras por fila"

M["Изменить позицию окна"] = "Cambiar posición de la ventana"

M["ui.change_aura_size_cfb1ee58"] = "Cambiar tamaño de auras"

M["Изменить фон"] = "Cambiar fondo"

M["ui.custom_background_your_color_and_opacity_class_c_5d363890"] = "Cambiar fondo: color y opacidad propios. Color de clase: el fondo usa el color de clase."

M["Иконки символов"] = "Iconos de glifos"

M["ui.class_colored_names_in_the_pvp_scoreboard_a8d2a85c"] = "Nombres con color de clase en la tabla JcJ"

M["ui.class_colored_names_07036e8e"] = "Nombres con color de clase"

M["Имена стражей врага"] = "Nombres de guardianes enemigos"

M["Имена стражей союзников"] = "Nombres de guardianes aliados"

M["Имена тотемов врага"] = "Nombres de tótems enemigos"

M["Имена тотемов союзников"] = "Nombres de tótems aliados"

M["Инструменты и утилиты"] = "Herramientas y utilidades"

M["Информация о зоне"] = "Información de zona"

M["ui.exclude_player_frame_23a89d59"] = "Excluir marco del jugador"

M["ui.use_custom_color_007e9eca"] = "Usar color propio"

M["Каждое открытие карты сбрасывает положение и масштаб на значения по умолчанию."] = "Cada vez que se abre el mapa, posición y escala vuelven a los valores predeterminados."

M["Камень возвращения уже закреплён первым слотом и не добавляется в список."] = "La piedra de hogar ya está fijada en la primera ranura y no se añade a la lista."

M["Канал набора в гильдию"] = "Canal de reclutamiento de hermandad"

M["Каналы"] = "Canales"

M["Карта SarychUI"] = "Mapa de SarychUI"

M["Карта становится прозрачнее, пока персонаж идёт. Наведение мыши возвращает обычную непрозрачность."] = "El mapa se vuelve más transparente mientras el personaje camina. Al pasar el ratón vuelve la opacidad normal."

M["Качество внешних теней"] = "Calidad de sombras externas"

M["Качество текстур"] = "Calidad de texturas"

M["ui.quest_items_are_shown_as_a_separate_group_in_the_480a0939"] = "Los objetos de misión se muestran como un grupo aparte en la separación inferior."

M["Классическая - три опциональных группы снизу.\nAdiBags - предметы раскладываются по секциям и сортируются как в AdiBags (квест, экипировка, расходники и т.д.)."] = "Clásico: tres grupos opcionales abajo.\nAdiBags: los objetos se reparten en secciones y se ordenan como en AdiBags (misión, equipo, consumibles, etc.)."

M["ui.classic_standard_wotlk_watchframe_dragonflight_h_cd268693"] = "Clásico: WatchFrame estándar de WotLK.\nDragonflight: cabecera y fuente; posición predeterminada de WoW, offset opcional estilo DragonUI."

M["Клик по всему окну чата"] = "Toda la ventana de chat es clicable"

M["Кнопка мыши для перемещения увеличенной карты. Колёсико масштабирует независимо."] = "Botón del ratón para mover el mapa ampliado. La rueda hace zoom por separado."

M["Колесо чата"] = "Rueda del chat"

M["Количество шагов"] = "Número de pasos"

M["Количество шагов для быстрой прокрутки"] = "Número de pasos del desplazamiento rápido"

M["Контроллер GC"] = "Controlador de GC"

M["Крик"] = "Gritar"

M["Кэш StatusBar"] = "Caché de StatusBar"

M["Кэш повторных обновлений StatusBar"] = "Caché de actualizaciones redundantes de StatusBar"

M["ui.lines_or_particles_f8c2a0e0"] = "Líneas o partículas"

M["Личные сообщения"] = "Susurros"

M["Локальное время"] = "Hora local"

M["Лёгкий"] = "Ligero"

M["Макс. дистанция камеры"] = "Distancia máxima de cámara"

M["ui.maximum_extra_size_for_center_icons_for_example__70aeff5b"] = "Máximo extra de los iconos centrales. Por ejemplo 0.20 = no más de +20% del tamaño normal."

M["Масштаб UI"] = "Escala de UI"

M["ui.scale_and_background_467f0737"] = "Escala y fondo"

M["ui.window_scale_7b7928a8"] = "Escala de ventana"

M["ui.scale_of_bag_and_bank_windows_1_0_100_independen_d85a69cc"] = "Escala de las ventanas de bolsa y banco (1.0 = 100%). Independiente de otros ajustes de tamaño."

M["ui.font_scale_5bee06e6"] = "Escala de fuente"

M["Менеджер экипировки"] = "Gestor de equipo"

M["Минимальный масштаб"] = "Escala mínima"

M["Минимальный размер иконки"] = "Tamaño mínimo de icono"

M["Модуль выключен. Включите модуль, чтобы открыть его настройки."] = "El módulo está desactivado. Actívelo para abrir sus ajustes."

M["Модуль выключен..."] = "Módulo desactivado..."

M["Модуль выключен: будет использована стандартная карта WoW.\nДля применения требуется перезагрузка интерфейса."] = "Módulo desactivado: se usará el mapa clásico de WoW.\nSe requiere recargar la interfaz."

M["Модуль выключен: будут использованы стандартные индикаторы WoW.\nДля применения требуется перезагрузка интерфейса."] = "Módulo desactivado: se usarán los indicadores clásicos de WoW.\nSe requiere recargar la interfaz."

M["Модуль не загружен"] = "El módulo no está cargado"

M["Модуль отображает ауры на индикаторах здоровья."] = "El módulo muestra auras en los indicadores de salud."

M["ui.in_arena_and_battlegrounds_tab_selects_enemy_pla_7b064175"] = "En arena y campos de batalla TAB selecciona jugadores enemigos, no monstruos."

M["На арене показывает номера arena1-5 на неймплейтах врагов вместо имени."] = "En arena, muestra los números arena1-5 en las placas enemigas en lugar del nombre."

M["ui.on_arena_hides_the_party_and_raid_labels_above_u_c1060b99"] = "En arena oculta las etiquetas «Grupo» y «Banda» sobre los marcos. Fuera de arena no las toca."

M["Нажмите клавишу для назначения. ESC - сбросить. Повторный клик - отмена."] = "Pulse una tecla para asignar. ESC - borrar. Clic de nuevo para cancelar."

M["Найдено кнопок: |cff33ff99%d|r"] = "Botones encontrados: |cff33ff99%d|r"

M["Насколько прозрачны неисследованные области после раскрытия тумана войны."] = "Qué tan transparentes son las zonas inexploradas tras revelar la niebla de guerra."

M["Насколько сильно сдвигается карта при перетаскивании с зажатой кнопкой перемещения."] = "Cuánto se mueve el mapa al arrastrar con el botón de desplazamiento pulsado."

M["Настройка главной панели команд и панелей действий"] = "Ajustes de la barra principal y las barras de acción"

M["Настройка миникарты"] = "Ajustes del minimapa"

M["Настройка отображения текста перезарядки и таймеров"] = "Ajustes de texto de reutilización y temporizadores"

M["Настройка чата и сообщений"] = "Ajustes de chat y mensajes"

M["Настройки заклинаний"] = "Ajustes de hechizos"

M["Настройки модификаций фреймов"] = "Ajustes de modificación de marcos"

M["Настройки параметров для: "] = "Ajustes para: "

M["Настройки условий отображения"] = "Ajustes de condiciones de visualización"

M["Не запоминать положение"] = "No recordar la posición"

M["ui.do_not_color_the_name_on_the_player_frame_applie_ef2a4fbc"] = "No colorear el nombre en el marco del jugador. Solo afecta a objetivo y foco."

M["ui.do_not_change_the_name_background_on_the_player__f708825b"] = "No cambiar el fondo del nombre en el marco del jugador. Solo afecta a objetivo y foco."

M["Не назначено"] = "Sin asignar"

M["Не отображать при ГКД"] = "Ocultar en GCD"

M["Не отправляет движку одинаковые значения полос здоровья, ресурсов и прогресса повторно."] = "No vuelve a enviar al motor los mismos valores de barras de salud, recursos o progreso."

M["Не показывать текст, если итоговый масштаб иконки меньше"] = "No mostrar texto si la escala final del icono es menor"

M["Не показывать текст, если ширина/высота иконки меньше"] = "No mostrar texto si el ancho/alto del icono es menor"

M["Неизвестная ошибка"] = "Error desconocido"

M["Неизвестный предмет (ID: %s)"] = "Objeto desconocido (ID: %s)"

M["Неймплейты врагов"] = "Placas de enemigos"

M["Нет доступных профилей"] = "No hay perfiles disponibles"

M["Нет настроек в этой секции."] = "No hay ajustes en esta sección."

M["Нет элементов в списке."] = "No hay elementos en la lista."

M["Новая Вкладка "] = "Nueva pestaña "

M["Нужен полный перезапуск игры."] = "Se requiere un reinicio completo del juego."

M["Обнаружение DLL"] = "Detección de DLL"

M["Обучающие подсказки"] = "Tutoriales"

M["ui.bypasses_client_api_limits_more_stable_accurate__38c7c541"] = "Elude los límites de la API del cliente: más estable, preciso y rápido. Sin Awesome se queda en el cliente normal."

M["Обычный чат"] = "Chat general"

M["Ограничение FPS"] = "Límite de FPS"

M["Оконный режим"] = "Modo ventana"

M["ui.colors_names_on_target_and_focus_frames_by_class_2ee662fd"] = "Colorea los nombres en objetivo y foco con el color de clase."

M["Оптимизация Lua"] = "Optimización Lua"

M["Оптимизация экрана загрузки"] = "Optimización de la pantalla de carga"

M["Открыть настройки SarychUI -> Карта."] = "Abrir ajustes de SarychUI -> Mapa."

M["Открыть настройки классических фреймов арены."] = "Abrir los ajustes de marcos de arena clásicos."

M["Открыть настройки стандартных сумок."] = "Abrir los ajustes de bolsas predeterminadas."

M["Открыть окно настроек Carbonite (/carb options)."] = "Abrir la ventana de ajustes de Carbonite (/carb options)."

M["Открыть окно настроек ElvUI NamePlates (/enp)."] = "Abrir la ventana de ajustes de ElvUI NamePlates (/enp)."

M["Отмена"] = "Cancelar"

M["Отслеживание заданий"] = "Seguimiento de misiones"

M["Офицеры"] = "Oficiales"

M["Оффлайн в гильдии"] = "Desconectados en hermandad"

M["Ошибки скриптов"] = "Errores de script"

M["Память Lua"] = "Memoria Lua"

M["Панели команд 1-4: %s/%s/%s/%s -> %s/%s/%s/%s"] = "Barras de acción 1-4: %s/%s/%s/%s -> %s/%s/%s/%s"

M["Перемещение карты"] = "Desplazamiento del mapa"

M["ui.tab_retargeting_0985137c"] = "Reasignación de TAB"

M["Пиксельное свечение"] = "Resplandor de píxel"

M["Плотность погоды"] = "Densidad del clima"

M["Подробные подсказки"] = "Descripciones detalladas"

M["Подсказки новичкам"] = "Consejos para principiantes"

M["Подтверждаю"] = "Confirmo"

M["ui.position_x_b3623749"] = "Posición X"

M["ui.position_y_444abafa"] = "Posición Y"

M["Позиция окна SarychUI сумки сброшена."] = "Posición de la ventana de bolsas de SarychUI restablecida."

M["Позиция окна банка SarychUI сумки сброшена."] = "Posición de la ventana de banco de SarychUI restablecida."

M["Пока удерживается {SUI_MODIFIER}, кнопка общения будет в стандартном состоянии и месте. При отпускании вернётся к настройке скрытия."] = "Mientras se mantiene {SUI_MODIFIER}, el botón social vuelve a su estado y lugar predeterminados. Al soltar, vuelve al ajuste de ocultación."

M["ui.show_a_frame_and_drag_handle_for_the_tracker_lik_7d1458af"] = "Mostrar marco y asa para arrastrar el rastreador (como minimapa / marcos)."

M["ui.show_glow_66edb6d2"] = "Mostrar resplandor"

M["Показывать иконки предметов, заклинаний и достижений в окне подсказок чата"] = "Mostrar iconos de objetos, hechizos y logros en la ventana de descripciones del chat"

M["Показывать кнопку общения при зажатии {SUI_MODIFIER}"] = "Mostrar el botón social al mantener {SUI_MODIFIER}"

M["ui.show_a_glow_on_this_spell_s_icon_ef0abc3a"] = "Mostrar resplandor en el icono de este hechizo"

M["ui.show_header_background_7dd547e5"] = "Mostrar fondo de cabecera"

M["Показывать это заклинание на неймплейтах"] = "Mostrar este hechizo en las placas"

M["Показывать это заклинание на неймплейтах. Все ранги с тем же названием тоже учитываются."] = "Mostrar este hechizo en las placas de nombre. Se incluyen todos los rangos con el mismo nombre."

M["ID заклинания. Остальные ранги с тем же названием подхватываются автоматически."] = "ID del hechizo. Los demás rangos con el mismo nombre se recogen automáticamente."

M["Поле боя"] = "Campo de batalla"

M["Пользовательский приоритет"] = "Prioridad personalizada"

M["Превью талантов"] = "Vista previa de talentos"

M["Предупреждение об угрозе"] = "Aviso de amenaza"

M["Предупреждения рейда"] = "Avisos de banda"

M["При смене типа карты требуется перезагрузка интерфейса."] = "Al cambiar el tipo de mapa hay que recargar la interfaz."

M["ui.anchor_to_name_9cf1406b"] = "Anclar al nombre"

M["Приоритет"] = "Prioridad"

M["Приоритет заклинания"] = "Prioridad del hechizo"

M["Проекционные текстуры"] = "Texturas proyectadas"

M["Прозрачность при движении"] = "Opacidad al moverse"

M["Прозрачность тумана войны"] = "Opacidad de la niebla de guerra"

M["ui.background_opacity_categories_bca21577"] = "Opacidad del fondo (categorías)"

M["ui.window_background_opacity_868a5242"] = "Opacidad del fondo de la ventana"

M["Простая рамка"] = "Marco simple"

M["Профиль GC"] = "Perfil de GC"

M["Пусто = название Blizzard. Ввод применяется кнопкой OK."] = "Vacío = nombre de Blizzard. La entrada se aplica con el botón OK."

M["Работает только при наличии nameplate_range.dll. Статус: Система."] = "Solo funciona con nameplate_range.dll. Estado: Sistema."

M["Развернуть окно"] = "Maximizar ventana"

M["ui.item_splitting_c1a8be68"] = "Separación de objetos"

M["Различные инструменты и утилиты"] = "Varias herramientas y utilidades"

M["ui.target_aura_size_c6238bfa"] = "Tamaño de auras del objetivo"

M["ui.size_of_buffs_and_debuffs_on_target_and_focus_fr_fa7f4ea3"] = "Tamaño de beneficios y perjuicios en objetivo y foco que no aplicó usted."

M["ui.size_of_buffs_and_debuffs_on_target_and_focus_fr_040d0993"] = "Tamaño de beneficios y perjuicios en objetivo y foco aplicados por usted (o su mascota)."

M["ui.own_aura_size_961747ec"] = "Tamaño de auras propias"

M["Размер текста (1-10 мин)"] = "Tamaño de texto (1-10 min)"

M["Размер текста (< 60 сек)"] = "Tamaño de texto (< 60 s)"

M["Размер текста (>10 мин)"] = "Tamaño de texto (> 10 min)"

M["Размер текста дистанции."] = "Tamaño del texto de distancia."

M["Размер текста для 1:00-9:59 и >=10 минут"] = "Tamaño de texto para 1:00-9:59 y >= 10 minutos"

M["Размер текста для значений в минутах >= 10"] = "Tamaño de texto para valores en minutos >= 10"

M["Размер текста для оставшегося времени менее 60 секунд"] = "Tamaño de texto cuando queda menos de 60 segundos"

M["ui.quest_tracker_text_size_dragonflight_only_defaul_5d6251be"] = "Tamaño de texto del rastreador (solo Dragonflight). Predeterminado 11, como la UI estándar."

M["Разрешение"] = "Resolución"

M["Разрешить от других игроков"] = "Permitir de otros jugadores"

M["Разрешить отображение этого заклинания в категории 'other' даже если оно наложено другим игроком"] = "Permitir mostrar este hechizo en la categoría 'other' aunque lo aplique otro jugador"

M["ui.dragonflight_style_placement_ec9f03e3"] = "Posición como en Dragonflight"

M["Режим беседы"] = "Modo conversación"

M["Режим загрузки"] = "Modo de carga"

M["Режим работы"] = "Modo de funcionamiento"

M["ui.split_mode_ca055c69"] = "Modo de separación"

M["Рейд"] = "Banda"

M["Рейдовые фреймы"] = "Marcos de banda"

M["Рекомендованная графика"] = "Gráficos recomendados"

M["Рекомендуемый уровень, рыбалка, территория и список подземелий на карте мира."] = "Nivel recomendado, pesca, territorio y lista de mazmorras en el mapa del mundo."

M["ui.glow_a4d6b553"] = "Resplandor"

M["Свечение кнопки действия"] = "Resplandor del botón de acción"

M["Свечение при автоприменении"] = "Resplandor al aplicar automáticamente"

M["Свободные слоты сумок"] = "Huecos libres de bolsas"

M["Сглаживание (MSAA)"] = "Suavizado (MSAA)"

M["ui.moves_the_tracker_from_the_default_wow_position__9045109d"] = "Desplaza el rastreador desde la posición predeterminada de WoW (con barras laterales) hacia el diseño DragonUI. Puede afinar X/Y y arrastrarlo."

M["Секция не найдена."] = "Sección no encontrada."

M["Системные"] = "Sistema"

M["ui.how_many_auras_to_show_in_one_row_on_the_player__ad6458a4"] = "Cuántas auras mostrar en una fila de la barra de beneficios del jugador."

M["ui.how_many_buffs_fit_in_one_row_on_the_target_fram_d1470f6e"] = "Cuántos beneficios caben en una fila del marco de objetivo. Un valor mayor alarga la fila."

M["Скорость авто-следования"] = "Velocidad de seguimiento"

M["Скорость наклона камеры"] = "Velocidad de inclinación de cámara"

M["Скорость поворота"] = "Velocidad de giro"

M["ui.hides_the_level_number_on_player_target_and_focu_f1b80927"] = "Oculta el número de nivel en los marcos de personaje, objetivo y foco."

M["Скрывать группу в рейде"] = "Ocultar grupo en banda"

M["Скрывать и показывать при зажатии {SUI_MODIFIER}"] = "Ocultar y mostrar al mantener {SUI_MODIFIER}"

M["Скрывать текст кулдауна на способностях с глобальным временем восстановления (ГКД ~1.5 сек)"] = "Ocultar el texto de reutilización en facultades con tiempo de recuperación global (GCD ~1.5 s)"

M["Скрытие аур, подсветка развеивания и управление баффами персонажа"] = "Ocultación de auras, resaltado de disipar y control de beneficios del personaje"

M["ui.hide_cffffd700target_of_target_r_auras_8b4d30b8"] = "Ocultar auras de \"|cFFFFD700objetivo del objetivo|r\""

M["ui.hide_auras_on_the_cffffd700target_of_target_r_fr_e69e25e8"] = "Ocultar auras en el marco de \"|cFFFFD700objetivo del objetivo|r\""

M["Скрыть и показывать при зажатии {SUI_MODIFIER}"] = "Ocultar y mostrar al mantener {SUI_MODIFIER}"

M["Скрыть кнопку друзей в чате"] = "Ocultar el botón de amigos en el chat"

M["Скрыть кнопку общения"] = "Ocultar botón social"

M["Скрыть кнопку общения в чате"] = "Ocultar el botón social en el chat"

M["Скрыть стрелки прокрутки вверх и вниз в чате"] = "Ocultar las flechas de desplazamiento del chat"

M["Скрыть стрелку перемещения в конец чата"] = "Ocultar la flecha para ir al final del chat"

M["ui.hide_party_raid_text_cfcf6ed3"] = "Ocultar el texto «Grupo/banda»"

M["ui.hide_elite_border"] = "Desactivar bordes de élite"
M["ui.hide_elite_border_desc"] = "Oculta los dragones en los marcos de objetivo y foco de criaturas de élite, poco comunes y jefes de mundo."
M["ui.hide_level_on_frames_ed781d3a"] = "Ocultar nivel en los marcos"

M["Смена режима аур на неймплейтах требует перезагрузки интерфейса."] = "Cambiar el modo de auras en placas requiere recargar la interfaz."

M["Спам лута"] = "Spam de botín"

M["Список"] = "Lista"

M["Стандартный"] = "Estándar"

M["Стиль контура текста дистанции."] = "Estilo de contorno del texto de distancia."

M["Стиль тумана"] = "Estilo de niebla"

M["Стиль тумана Leatrix"] = "Estilo de niebla Leatrix"

M["Стиль чата"] = "Estilo de chat"

M["Стиль шрифта"] = "Estilo de fuente"

M["ui.arrows_bullets_and_similar_ammunition_are_shown__2d570e86"] = "Flechas, balas y munición similar se muestran como un grupo aparte en la separación inferior."

M["ui.countdown_timers_on_invites_the_party_raid_invit_f476f420"] = "Temporizadores de cuenta atrás:\n* En invitaciones: ventana de grupo/banda y diálogo de listo de mazmorra (LFG).\n* Antes de abrir puertas: centro de la pantalla antes de arena o campo de batalla."

M["Также применятся настройки чата."] = "También se aplicarán los ajustes de chat."

M["Такое исключение уже есть в списке."] = "Esa excepción ya está en la lista."

M["Текст перезарядки"] = "Texto de reutilización"

M["Текст статуса игрока"] = "Texto de estado del jugador"

M["Текст статуса питомца"] = "Texto de estado de la mascota"

M["Текст статуса цели"] = "Texto de estado del objetivo"

M["Тени"] = "Sombras"

M["Тип индикаторов здоровья"] = "Tipo de indicadores de salud"

M["Масштаб стандартных индикаторов здоровья WoW."] = "Escala de las placas de salud clásicas de WoW."

M["Тип карты"] = "Tipo de mapa"

M["Тип фреймов арены"] = "Tipo de marcos de arena"

M["ui.thickness_3c149a80"] = "Grosor"

M["ui.quest_tracker_caa65768"] = "Rastreador de misiones"

M["Тяжёлый"] = "Pesado"

M["Угроза в процентах"] = "Amenaza en porcentaje"

M["Удалить заклинание"] = "Eliminar hechizo"

M["Удалить это заклинание из списка"] = "Eliminar este hechizo de la lista"

M["Уже совпадает с целевыми значениями."] = "Ya coincide con los valores objetivo."

M["Умное управление Lua и защита от лишних обновлений StatusBar."] = "Gestión inteligente de Lua y protección contra actualizaciones redundantes de StatusBar."

M["Уровень предмета"] = "Nivel de objeto"

M["Фильтр нецензурной лексики"] = "Filtro de groserías"

M["Фильтрация текстур"] = "Filtrado de texturas"

M["ui.name_background_9b08b4c8"] = "Fondo del nombre"

M["ui.bag_and_bank_window_background_without_item_cate_0e76b0e4"] = "Fondo de bolsa y banco sin categorías. Predeterminado 65%. 0: totalmente transparente, 1: opaco."

M["ui.window_background_when_item_categories_adibags_a_089748db"] = "Fondo de la ventana con «categorías de objetos» (AdiBags) activadas. Predeterminado 85%."

M["Фреймы арены"] = "Marcos de arena"

M["Функционал"] = "Funciones"

M["ui.color_92ab62ad"] = "Color"

M["ui.glow_color_and_opacity_opens_the_standard_color__7cf23acb"] = "Color y opacidad del resplandor. Abre el selector de color estándar."

M["ui.color_and_opacity_of_the_background_behind_the_n_8510128f"] = "Color y opacidad del fondo detrás del nombre. Alfa 0 oculta el fondo por completo."

M["Цвет класса"] = "Color de clase"

M["Цвет класса на неймплейтах"] = "Color de clase en placas"

M["Цвет неисследованных областей после раскрытия тумана войны."] = "Color de las zonas inexploradas tras revelar la niebla de guerra."

M["Цвет сложности заданий"] = "Color de dificultad de misiones"

M["Цвет текста по умолчанию"] = "Color de texto predeterminado"

M["Цель цели"] = "Objetivo del objetivo"

M["Цель: %s @ %s Hz (или макс. монитора)."] = "Objetivo: %s @ %s Hz (o el máximo del monitor)."

M["ui.frequency_913df43b"] = "Frecuencia"

M["Частота обновления"] = "Frecuencia de actualización"

M["Чувствительность мыши"] = "Sensibilidad del ratón"

M["Чувствительность перемещения"] = "Sensibilidad de desplazamiento"

M["Шаги для боя, простоя и загрузки выбираются профилем автоматически. Аварийный порог сам повышается, если полная очистка заняла слишком много времени."] = "Los pasos de combate, inactividad y carga los elige el perfil automáticamente. El umbral de emergencia sube solo si una limpieza completa tarda demasiado."

M["ui.dragonflight_style_header_40e94434"] = "Cabecera estilo Dragonflight"

M["ui.aura_row_width_ab46558c"] = "Anchura de la fila de auras"

M["ui.section_header_font_443e3a67"] = "Fuente de encabezados de sección"

M["ui.font_for_section_titles_quests_equipment_etc_in__79295d69"] = "Fuente de los títulos de sección (Misiones, Equipo, etc.) en modo AdiBags."

M["Шрифт текста дистанции на неймплейте."] = "Fuente del texto de distancia en la placa."

M["ui.emoji_in_speech_bubbles_above_characters_4b10fbd9"] = "Emojis en bocadillos sobre los personajes"

M["Эмоции"] = "Emociones"

M["Сохранено"] = "Guardado"

M["Эффект свечения"] = "Efecto de resplandor"

M["Эффект смерти"] = "Efecto de muerte"

M["активен, пропущено %d повторов"] = "activo, se omitieron %d actualizaciones redundantes"

M["обрабатывается DLL"] = "gestionado por la DLL"

M["ожидает активации"] = "esperando activación"

M["отключён"] = "desactivado"

M["Фраза %d - текст"] = "Frase %d - texto"

M["Фраза %d - эмоция"] = "Frase %d - emoción"

M["ui.slash_command_after_the_text_for_example_dance_o_c8e8b347"] = "Comando slash tras el texto, por ejemplo /dance o /танец"

M["Хил"] = "Sana"

M["Огонь"] = "Fuego"

M["Рывок"] = "Cargar"

M["Звёзды"] = "Estrellas"

M["Кулдаун"] = "Reutilización"

M["Ресурс"] = "Recurso"

M["Радиус"] = "Alcance"

M["Недоступно"] = "Inutilizable"

M["Все элементы скрыты."] = "Todos los elementos están ocultos."

M["Кнопка"] = "Botón"

M["Опыт"] = "EXP"

M["Репутация"] = "Reputación"

M["Комбо"] = "Combo"

M["Воин"] = "Guerrero"

M["Жрец"] = "Sacerdote"

M["Маг"] = "Mago"

M["ui.pet_31cd9c45"] = "Mascota"

M["Способность пока недоступна."] = "La facultad aún no está lista."

M["Вы должны подождать."] = "Debe esperar."

M["Нет места."] = "Inventario lleno."

M["Задание выполнено: Убить 10 волков"] = "Misión completada: Mata 10 lobos"

M["Убить волков: 1/10"] = "Matar lobos: 1/10"

M["Ануб'арак кричит: Ваша смерть неизбежна!"] = "Anub'arak grita: ¡Vuestra muerte es inevitable!"

M["Вспышка света"] = "Destello de Luz"

M["Огненный шар"] = "Bola de Fuego"

M["Случайное подземелье"] = "Mazmorra aleatoria"

M["Войти в подземелье"] = "Entrar en la mazmorra"

M["Покинуть очередь"] = "Abandonar cola"

M["Уровень предмета 284"] = "Nivel de objeto 284"

M["Уникальный экипируемый"] = "Único-equipado"

M["Достижение"] = "Logro"

M["Уровень 80"] = "Nivel 80"

M["Защитник Ледяных Пустошей"] = "Campeón de Páramos de Hielo"

M["Падение Короля-лича"] = "La caída del Rey Exánime"

M["Слава рейдеру Ледяной Короны"] = "Gloria del asaltante de Corona de Hielo"

M["Уровень 10"] = "Nivel 10"

M["Тёмная Скорбь"] = "Agonía de Sombras"

M["Вал'анир"] = "Val'anyr"

M["Громовая ярость"] = "Furia del Trueno"

M["Сульфурас"] = "Sulfuras"

M["Атиеш"] = "Atiesh"

M["Таласский клинок"] = "Thori'dal"

M["Неизвестен"] = "Desconocido"

M["Неизвестна"] = "Desconocida"

M["Включить/выключить "] = "Activar/desactivar "

M["Открыть настройки "] = "Abrir ajustes: "

M["Открыть окно настроек "] = "Abrir ventana de ajustes: "

M["При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Включение - сразу; выключение из списка Модификаций - после /reload."] = "La activación es inmediata; quítalo de AddOns tras /reload."

M["Включение - сразу; выключение - после /reload."] = "La activación es inmediata; la desactivación tras /reload."

M["обнаружена standalone-версия"] = "se encontró una versión independiente"

M["обнаружена standalone-версия "] = "se encontró una versión independiente: "

M["Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "Desactívela en la lista de addons para usar la versión integrada de SarychUI."

M["будет убран из Интерфейс -> Модификации после перезагрузки (/reload)."] = "se quitará de Interfaz -> AddOns tras /reload."

M["настройки недоступны. Проверьте Lua errors."] = "ajustes no disponibles. Compruebe los errores de Lua."

M[" очков достижений"] = " puntos de logro"

M["Отключить"] = "Desactivar"

M["Опции"] = "Opciones"

M["Сбросить"] = "Restablecer"

M["По умолчанию"] = "Predeterminado"

M["Вернуть стандартную позицию"] = "Restablecer la posición predeterminada"

M["Отладочный лог совместимости"] = "Registro de depuración de compatibilidad"

M["Включить управление сборкой мусора"] = "Activar gestor de recolección de basura"

M["Пользовательский"] = "Personalizado"

M["GC step (обычный), KB"] = "GC step (normal), KB"

M["GC step (бой), KB"] = "GC step (combate), KB"

M["GC step (простой), KB"] = "GC step (inactivo), KB"

M["GC step (загрузка), KB"] = "GC step (carga), KB"

M["Порог аварийной полной очистки, MB"] = "Umbral de GC total de emergencia, MB"

M["Время до idle-режима, сек"] = "Tiempo de inactividad, seg"

M["Диагностический вывод"] = "Salida de diagnóstico"

M["Полная очистка сейчас (вне боя)"] = "Recolección completa ahora (fuera de combate)"

M["Запускает полную сборку мусора вне боя. В бою недоступно."] = "Ejecuta una recolección de basura completa fuera de combate. No disponible en combate."

M["Модуль Runtime не загружен"] = "Runtime module is not loaded"

M["Готовый баланс плавности кадров и скорости очистки памяти."] = "A ready-made balance between frame smoothness and memory cleanup speed."

M["Авто подтверждение"] = "Confirmación automática"

M["Контроль"] = "Control de masas"

M["Путь к шрифту"] = "Ruta de la fuente"

M["Полный путь к .ttf (пример: Fonts\\FRIZQT__.TTF)"] = "Ruta completa al .ttf (p. ej. Fonts\\FRIZQT__.TTF)"

M["Условия отображения"] = "Condiciones de visualización"

M["Поведение"] = "Comportamiento"

M["ui.action_bar_0b0a9a7e"] = "Barra de acción"

M["Включить или отключить модуль панели действий полностью."] = "Activar o desactivar por completo el módulo de la barra de acción."

M["Цветовая индикация"] = "Indicación por color"

M["Включить цветовую индикацию"] = "Activar indicación por color"

M["Включить или отключить цветовую индикацию кнопок панели действий"] = "Activar o desactivar la indicación por color de los botones de la barra de acción"

M["Обесцвеченный при кулдауне"] = "Atenuar en reutilización"

M["Делать кнопки серыми при кулдауне больше 1.5 секунд"] = "Hacer grises los botones cuando estén en reutilización más de 1.5 segundos"

M["Прозрачность при кулдауне"] = "Alpha de reutilización"

M["Прозрачность кнопок при кулдауне (0 - невидимый, 1 - дефолт)"] = "Valor de alpha de los botones en reutilización (0 - invisible, 1 - predeterminado)"

M["Синий цвет при недостатке ресурса"] = "Azul por recursos insuficientes"

M["Делать кнопки синими при недостатке маны, энергии или ярости"] = "Hacer azules los botones cuando falte maná, energía o ira"

M["Красный цвет вне радиуса"] = "Rojo fuera de alcance"

M["Делать кнопки красными когда цель вне радиуса действия"] = "Hacer rojos los botones cuando el objetivo esté fuera de alcance"

M["Темно-серый цвет при недоступности"] = "Gris oscuro cuando no se pueda usar"

M["Делать кнопки темно-серыми когда способность недоступна"] = "Hacer gris oscuro los botones cuando la habilidad no se pueda usar"

M["Скрыть горячие клавиши на кнопках панели действий"] = "Ocultar el texto de los atajos en los botones de la barra de acción"

M["Показывать горячие клавиши во время боя, даже если они скрыты"] = "Mostrar los atajos durante el combate, aunque estén ocultos"

M["Показывать при нажатии {SUI_MODIFIER}"] = "Mostrar con {SUI_MODIFIER}"

M["Показывать горячие клавиши при зажатой клавише {SUI_MODIFIER}"] = "Mostrar los atajos al mantener pulsada la tecla {SUI_MODIFIER}"

M["Показывать при выбранной цели"] = "Mostrar con objetivo seleccionado"

M["Показывать горячие клавиши (при скрытии по настройке), пока выбрана цель; при снятии цели снова скрываются. Работает вместе с показом в бою и при {SUI_MODIFIER}. На названия макросов не влияет."] = "Mientras tengas un objetivo, mostrar los atajos (si están ocultos); se ocultan de nuevo al quitar el objetivo. Funciona con visibilidad en combate y {SUI_MODIFIER}. No afecta a los nombres de macros."

M["Плавное появление горячих клавиш при входе в бой и плавное скрытие при выходе"] = "Aparición/desaparición suave de los atajos tras el combate"

M["Время появления"] = "Tiempo de desvanecimiento"

M["Время плавного появления/исчезновения горячих клавиш (в секундах)"] = "Tiempo de la transición suave de los atajos (en segundos)"

M["Макросы"] = "Macros"

M["Скрыть название макросов"] = "Ocultar nombres de macros"

M["Скрыть названия макросов на кнопках панели действий"] = "Ocultar los nombres de macros en los botones de la barra de acción"

M["Скрыть грифонов"] = "Ocultar grifos"

M["Скрыть грифонов по бокам панели действий"] = "Ocultar los grifos a los lados de la barra de acción"

M["Скрыть фоновые текстуры панелей действий"] = "Ocultar fondos de las barras de acción"

M["Скрыть фоновые текстуры основных панелей действий"] = "Ocultar las texturas de fondo de las barras de acción principales"

M["Скрыть фоновые текстуры панелей: форм, питомца, обладания"] = "Ocultar fondos de formas, mascota y posesión"

M["Скрыть фоновые текстуры панелей смены форм, питомца и обладания"] = "Ocultar las texturas de fondo de las barras de formas, mascota y posesión"

M["Скрыть полосу максимального уровня"] = "Ocultar barra de nivel máximo"

M["Скрыть кнопку связки ключей"] = "Ocultar botón del llavero"

M["Скрыть кнопки переключения страниц"] = "Ocultar botones de página"

M["Скрыть кнопки переключения страниц (стрелки вверх/вниз)"] = "Ocultar los botones de página de la barra (flechas arriba/abajo)"

M["Скрыть номера страниц по умолчанию"] = "Ocultar números de página por defecto"

M["Показывать номера страниц во время боя"] = "Mostrar los números de página durante el combate"

M["Показывать номера страниц при зажатой клавише {SUI_MODIFIER}"] = "Mostrar los números de página al mantener {SUI_MODIFIER}"

M["Плавное появление номеров страниц при входе в бой и плавное скрытие при выходе"] = "Los números de página aparecen al entrar en combate y se ocultan al salir"

M["Время плавного появления/исчезновения номеров страниц (в секундах)"] = "Duración del fundido de los números de página (segundos)"

M["Прозрачность обводки кнопок"] = "Transparencia del contorno de botones"

M["Прозрачность обводки кнопок панели действий"] = "Transparencia del contorno de los botones de acción"

M["Прозрачность кнопок микроменю"] = "Transparencia de botones del micromenú"

M["Прозрачность кнопок микроменю (кнопки персонажа, талантов и т.д.)"] = "Transparencia de los botones del micromenú (personaje, talentos, etc.)"

M["ui.bag_button_transparency_e844ea66"] = "Transparencia de las bolsas"

M["Прозрачность кнопок сумок на панели действий"] = "Transparencia de los botones de bolsas en la barra de acción"

M["Скрыть полосу репутации"] = "Ocultar barra de reputación"

M["Скрыть полосу репутации по умолчанию"] = "Ocultar la barra de reputación por defecto"

M["Показывать полосу репутации при зажатой клавише {SUI_MODIFIER} (если отслеживается)"] = "Mostrar la barra de reputación al mantener {SUI_MODIFIER} (si hay facción seguida)"

M["Показывать при изменении репутации"] = "Mostrar al cambiar la reputación"

M["Временно показывает полосу репутации при получении или потере репутации."] = "Muestra temporalmente la barra de reputación al ganar o perder reputación."

M["Плавность появления/исчезновения полосы репутации"] = "Duración del desvanecimiento de la barra de reputación"

M["Длительность анимации появления и исчезновения полосы репутации."] = "Duración de la animación de aparición/desaparición de la barra de reputación."

M["Время отображения полосы репутации"] = "Tiempo de visualización de la barra de reputación"

M["Сколько секунд полоса репутации остается видимой после изменения репутации."] = "Cuánto tiempo permanece visible la barra de reputación tras un cambio."

M["Скрыть полосу опыта"] = "Ocultar barra de experiencia"

M["Скрыть полосу опыта по умолчанию"] = "Ocultar la barra de experiencia por defecto"

M["Показывать полосу опыта при зажатой клавише {SUI_MODIFIER}"] = "Mostrar la barra de experiencia al mantener {SUI_MODIFIER}"

M["Показывать при получении опыта"] = "Mostrar al ganar experiencia"

M["Показывать полосу опыта при получении опыта"] = "Mostrar la barra de experiencia al ganar experiencia"

M["Время плавного появления/исчезновения полосы опыта (в секундах)"] = "Duración del fundido de la barra de experiencia (segundos)"

M["Время отображения"] = "Tiempo visible"

M["Время отображения полосы опыта после получения опыта (в секундах)"] = "Cuánto tiempo permanece visible la barra de experiencia tras ganar XP (segundos)"

M["Скрывать боковые панели"] = "Ocultar paneles laterales"

M["Скрывать боковые панели и отображать при наведении курсора"] = "Ocultar los paneles laterales y mostrarlos al pasar el ratón"

M["Показывать боковые панели при зажатой клавише {SUI_MODIFIER}"] = "Mostrar los paneles laterales al mantener {SUI_MODIFIER}"

M["Показывать в бою"] = "Mostrar en combate"

M["Показывать при {SUI_MODIFIER}"] = "Mostrar con {SUI_MODIFIER}"

M["Исчезать после боя"] = "Desvanecer tras el combate"

M["Время исчезновения"] = "Tiempo de desvanecimiento"

M["Скрыть названия макросов"] = "Ocultar nombres de macros"

M["Цвет кулдауна"] = "Color de reutilización"

M["Прозрачность кулдауна"] = "Alpha de reutilización"

M["Цвет маны"] = "Color de maná"

M["Цвет дистанции"] = "Color de alcance"

M["Цвет недоступности"] = "Color inutilizable"

M["Показывать панели при {SUI_MODIFIER}"] = "Mostrar paneles con {SUI_MODIFIER}"

M["Скрыть декоративные элементы"] = "Ocultar elementos decorativos"

M["Скрыть фоновые текстуры панели форм"] = "Ocultar fondos de la barra de formas"

M["Скрыть фоновые текстуры панели питомца"] = "Ocultar fondos de la barra de mascota"

M["Скрыть фоновые текстуры панели обладания"] = "Ocultar fondos de la barra de posesión"

M["Скрыть текстуры бонусной панели действий"] = "Ocultar texturas de la barra adicional"

M["Скрыть номера страниц"] = "Ocultar números de página"

M["Показывать номера страниц в бою"] = "Mostrar números de página en combate"

M["Показывать номера страниц при {SUI_MODIFIER}"] = "Mostrar números de página con {SUI_MODIFIER}"

M["Плавное исчезновение номеров страниц после боя"] = "Desvanecer números de página tras el combate"

M["Время исчезновения номеров страниц"] = "Tiempo de desvanecimiento de números de página"

M["Показывать полосу опыта при {SUI_MODIFIER}"] = "Mostrar barra de experiencia con {SUI_MODIFIER}"

M["Показывать полосу опыта при получении"] = "Mostrar barra de experiencia al ganar"

M["Время исчезновения полосы опыта"] = "Tiempo de desvanecimiento de la barra de EXP"

M["Время отображения полосы опыта"] = "Tiempo de visualización de la barra de EXP"

M["Показывать полосу репутации при {SUI_MODIFIER}"] = "Mostrar barra de reputación con {SUI_MODIFIER}"

M["Включить прозрачность обводки кнопок"] = "Activar alpha del borde de botones"

M["Включить прозрачность кнопок микроменю"] = "Activar alpha del micromenú"

M["Неймплейты"] = "Placas de nombre"

M["Сейчас редактируются параметры для режима: %s"] = "Editando ajustes de visualización para: %s"

M["Эти настройки доступны только для режима Классические WoW."] = "Estos ajustes solo están disponibles en el modo Classic WoW."

M["Выбор типа карты."] = "Elige qué addon de mapa usar."

M["Показать:"] = "Show:"

M["Входы в подземелья"] = "Dungeon Entrances"

M["Полеты Альянса"] = "Alliance Flight Points"

M["Полеты Орды"] = "Horde Flight Points"

M["Корабли Альянса"] = "Alliance Ships"

M["Дирижабли Орды"] = "Horde Zeppelins"

M["Уровни локаций"] = "Zone Levels"

M["Координаты"] = "Coordinates"

M["Целители душ"] = "Spirit healers"

M["Переходы зон"] = "Zone crossings"

M["Курсор"] = "Cursor"

M["Подземелья"] = "Instances"

M["%d-чел."] = "%d-man"

M["Цели задания"] = "Quest objectives"

M["Скрыть полностью"] = "Hide completely"

M["Только области на карте"] = "Map areas only"

M["Карта SarychUI отключена: включён отдельный аддон %s. Отключите его в списке аддонов."] = "SarychUI Map is disabled: standalone addon %s is enabled. Disable it in the addon list."

M["Открыть настройки Carbonite"] = "Abrir ajustes de Carbonite"

M["Стиль контура текста дистанции (как в ElvUI NamePlates)."] = "Estilo de contorno del texto de distancia (mismas opciones que ElvUI NamePlates)."

M["Перезагрузить интерфейс"] = "Recargar interfaz"

M["Выполнить /reload для применения изменений."] = "Ejecuta /reload para aplicar los cambios."

M["Модуль автоматически подтверждает различные диалоги."] = "El módulo de confirmación automática confirma varios diálogos."

M["Модуль отображает эффекты контроля на экране."] = "El módulo de control de masas muestra efectos de CC en pantalla."

M["Модуль улучшает интерфейс чата дополнительными функциями."] = "El módulo de chat mejora la interfaz del chat con funciones adicionales."

M["Модуль фильтрует надоедливые сообщения об ошибках."] = "El módulo de filtro de errores oculta mensajes de error molestos."

M["Модуль позволяет перемещать и настраивать фреймы юнитов."] = "El módulo de marcos permite mover y personalizar los marcos de unidad."

M["Модуль настраивает главную панель действий."] = "El módulo de la barra principal personaliza la barra de acción principal."

M["Модуль улучшает и настраивает миникарту."] = "El módulo del minimapa mejora y personaliza el minimapa."

M["Модуль предоставляет различные полезные функции."] = "El módulo Otros ofrece varias funciones de utilidad."

M["Подтверждать лут"] = "Confirmar botín"

M["Автоматически подтверждать броски на предметы."] = "Confirmar automáticamente las tiradas de botín."

M["Подтверждать привязку"] = "Confirmar vinculación"

M["Автоматически подтверждать привязку предметов."] = "Confirmar automáticamente la vinculación de objetos."

M["Подтверждать удаление"] = "Confirmar eliminación"

M["Автоматически подтверждать удаление предметов."] = "Confirmar automáticamente la eliminación de objetos."

M["Подтверждать квесты"] = "Confirmar misión"

M["Автоматически подтверждать диалоги квестов."] = "Confirmar automáticamente los diálogos de misión."

M["Показывать иконку"] = "Mostrar icono"

M["Показывать иконку при воздействии эффектов контроля."] = "Mostrar el icono de CC cuando estés afectado por control de masas."

M["Размер иконки"] = "Tamaño del icono"

M["Размер иконки контроля."] = "Tamaño del icono de CC."

M["Позиция иконки"] = "Posición del icono"

M["Позиция иконки контроля на экране."] = "Posición del icono de CC en pantalla."

M["Показывать таймер"] = "Mostrar temporizador"

M["Показывать оставшееся время эффектов контроля."] = "Mostrar el tiempo restante de los efectos de CC."

M["Включить панель чата с быстрыми кнопками каналов."] = "Activar la barra de chat con botones rápidos de canal."

M["Позиция панели чата."] = "Posición de la barra de chat."

M["Временные метки"] = "Marcas de tiempo"

M["Показывать временные метки в чате."] = "Mostrar marcas de tiempo en el chat."

M["Цвета классов"] = "Colores de clase"

M["Окрашивать имена игроков по классу."] = "Colorear los nombres de los jugadores según su clase."

M["Короткие названия каналов"] = "Nombres cortos de canal"

M["Использовать сокращённые названия каналов."] = "Usar nombres abreviados de canales."

M["Фильтры"] = "Filtros"

M["Настроить какие ошибки фильтровать."] = "Configurar qué errores filtrar."

M["Перемещать фреймы"] = "Mover marcos"

M["Разрешить перемещение фреймов юнитов."] = "Permitir mover los marcos de unidad."

M["Показывать индикатор боя на фреймах."] = "Mostrar el indicador de combate en los marcos."

M["Текст фрейма"] = "Texto del marco"

M["Показывать имя"] = "Mostrar nombre"

M["Показывать уровень"] = "Mostrar nivel"

M["Показывать класс"] = "Mostrar clase"

M["Скрыть оформление"] = "Ocultar arte"

M["Скрыть фоновое оформление главного меню."] = "Ocultar el arte de fondo de la barra principal."

M["Скрыть украшения с грифонами."] = "Ocultar las decoraciones de grifos."

M["Показывать кнопки"] = "Mostrar botones"

M["Настроить какие кнопки показывать."] = "Configurar qué botones mostrar."

M["Форма"] = "Forma"

M["Форма миникарты (квадрат или круг)."] = "Forma del minimapa (cuadrado o redondo)."

M["Квадрат"] = "Cuadrado"

M["Круг"] = "Redondo"

M["Зум"] = "Zoom"

M["Включить кнопки зума."] = "Activar botones de zoom."

M["Показывать баффы"] = "Mostrar beneficios"

M["Отображать баффы на неймплейтах."] = "Mostrar beneficios en las placas de nombre."

M["Показывать дебаффы"] = "Mostrar perjuicios"

M["Отображать дебаффы на неймплейтах."] = "Mostrar perjuicios en las placas de nombre."

M["Макс. иконок"] = "Máx. de iconos"

M["Максимальное количество иконок для отображения."] = "Número máximo de iconos a mostrar."

M["Только мои"] = "Solo míos"

M["Показывать только ауры наложенные вами."] = "Mostrar solo auras lanzadas por ti."

M["Показывать длительность"] = "Mostrar duración"

M["Отображать оставшуюся длительность аур."] = "Mostrar la duración restante de las auras."

M["Видимость"] = "Visibilidad"

M["ESC как OK"] = "ESC como Aceptar"

M["Разрешить клавише ESC подтверждать диалоги."] = "Permitir que la tecla ESC confirme diálogos."

M["Без ошибок в бою"] = "Sin errores en combate"

M["Скрывать ошибки во время боя."] = "Ocultar errores durante el combate."

M["Верх"] = "Arriba"

M["Низ"] = "Abajo"

M["Лево"] = "Izquierda"

M["Право"] = "Derecha"

M["Центр"] = "Centro"

M["Верх слева"] = "Arriba a la izquierda"

M["Верх справа"] = "Arriba a la derecha"

M["Низ слева"] = "Abajo a la izquierda"

M["Низ справа"] = "Abajo a la derecha"

M["Ctrl+ЛКМ по вкладке - |cFFFFD700окно копирования|r"] = "Ctrl+Clic en pestaña - |cFFFFD700ventana de copia|r"

M["Включить копирование чата по Ctrl+ЛКМ по вкладке чата"] = "Activar la copia del chat con Ctrl+Clic en la pestaña del chat"

M["Сообщения: %d"] = "Mensajes: %d"

M["Перетащите для изменения размера | ПКМ для закрытия"] = "Arrastra para cambiar el tamaño | Clic derecho para cerrar"

M["Настройки окна"] = "Ajustes de ventana"

M["Базовое смещение"] = "Desplazamiento base"

M["Базовое смещение окна подсказок"] = "Desplazamiento base de la ventana emergente"

M["Смещение для питомца"] = "Desplazamiento de mascota"

M["Дополнительное смещение окна подсказок для питомца"] = "Desplazamiento adicional de la ventana emergente cuando la mascota está activa"

M["Показывать иконки в окне подсказок"] = "Mostrar iconos en la ventana emergente"

M["Показывать иконки предметов, заклинаний и достижений в сообщениях чата"] = "Mostrar iconos de objetos, hechizos y logros en los mensajes del chat"

M["Профиль сброшен на настройки по умолчанию."] = "Perfil restablecido a los valores predeterminados."

M["Модуль включён."] = "Módulo activado."

M["Модуль отключён."] = "Módulo desactivado."

M["|cFFFFD700Ctrl+Shift+Enter|r: Крик"] = "|cFFFFD700Ctrl+Shift+Enter|r: Gritar"

M["|cFFFFD700Shift+Enter|r: Сказать"] = "|cFFFFD700Shift+Enter|r: Hablar"

M["|cFFFFD700Ctrl+Enter|r: Авто"] = "|cFFFFD700Ctrl+Enter|r: Auto"

M["Включить/выключить !!!ClassicAPI"] = "Activar/desactivar !!!ClassicAPI"

M["Библиотека для эмуляции аспектов Classic API. Переключатель runtime-флага; файлы библиотеки остаются загруженными (Library to emulate aspects of the Classic API).\n\nАвтор: "] = "Biblioteca que emula partes de la API Classic. Solo un flag de runtime; los archivos siguen cargados.\n\nAutor: "

M["\nВерсия: "] = "\nVersión: "

M["|cffff0000Обнаружена standalone-версия Auctionator.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: Auctionator.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff9900Auctionator:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900Auctionator:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия Auctionator.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: Auctionator.|r Desactívala en la lista de addons."

M["|cffff8080Auctionator:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080Auctionator:|r ajustes no disponibles. Revisa los errores de Lua."

M["Включить/выключить Auctionator. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar Auctionator. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Открыть настройки Auctionator"] = "Abrir ajustes: Auctionator"

M["Открыть окно настроек Auctionator (Interface -> AddOns -> Auctionator)"] = "Abrir ventana de ajustes: Auctionator (Interface -> AddOns -> Auctionator)"

M["Легковесный аддон, который делает покупку, продажу и управление аукционами легким и быстрым.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Addon ligero para comprar, vender y gestionar subastas más rápido.\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["Показывать дистанцию на неймплейтах. Нужен nameplate_range.dll (статус: Система). Настройки шрифта и позиции - в Модули -> Индикаторы здоровья."] = "Mostrar distancia en nameplates. Requiere nameplate_range.dll (estado: Sistema). Fuente y posición: Módulos -> Indicadores de salud."

M["Показывает FPS, задержку (мс) и память аддонов (МБ) под окном чата. Видимость следует за чатом; при открытии строки ввода индикатор смещается ниже."] = "Muestra FPS, latencia (ms) y memoria de addons (MB) bajo la ventana de chat. La visibilidad sigue al chat; el indicador baja cuando se abre la línea de escritura."

M["Показывает FPS и задержку (мс) под окном чата. Видимость следует за чатом; при открытии строки ввода индикатор смещается ниже."] = "Muestra FPS y latencia (ms) bajo la ventana de chat. La visibilidad sigue al chat; el indicador baja cuando se abre la línea de escritura."

M["Показывает дистанцию до юнита на неймплейте (классические и ElvUI).\n\nТребуется nameplate_range.dll - без неё текст не появится. Статус DLL: Система.\n\nШрифт, размер, контур, тень и смещение настраиваются в Модули -> Индикаторы здоровья -> Дистанция до неймплейта.\n\nАвтор: "] = "Muestra la distancia a la unidad en nameplates (clásicos y ElvUI).\n\nRequiere nameplate_range.dll: sin ella no aparece el texto. Estado de la DLL: Sistema.\n\nFuente, tamaño, contorno, sombra y desplazamiento: Módulos -> Indicadores de salud -> Distancia del nameplate.\n\nAutor: "

M["Показывать при зажатом {SUI_MODIFIER}"] = "Mostrar al mantener {SUI_MODIFIER}"

M["Показывать информацию о владельцах предметов только при зажатой клавише {SUI_MODIFIER}"] = "Mostrar quién tiene el objeto solo al mantener {SUI_MODIFIER}"

M["|cff808080Совместим с SarychUI Bags, классическими сумками и Bagnon - дополняет UI тултипами «у кого какой предмет».|r"] = "|cff808080Compatible con SarychUI Bags, bolsas clásicas y Bagnon: añade tooltips de quién tiene cada objeto.|r"

M["Хранит информацию об инвентаре ваших персонажей и показывает тултипы с информацией о том, у кого какие предметы (Stores inventory information about your characters and shows tooltips for telling who has what).\n\nАвтор: "] = "Guarda el inventario de tus personajes y muestra tooltips de quién tiene cada objeto.\n\nAutor: "

M["|cffff0000Обнаружена standalone-версия BASpammer.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: BASpammer.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cff1784d1BASpammer|r будет загружен после перезагрузки интерфейса (/reload)."] = "|cff1784d1BASpammer|r se cargará tras recargar la interfaz (/reload)."

M["Включить или выключить BASpammer."] = "Activar o desactivar BASpammer."

M["|cff1784d1Baud Bag|r отключён. Для корректного возврата стандартных сумок нужен /reload."] = "|cff1784d1Baud Bag|r está desactivado. Hace falta /reload para restaurar las bolsas estándar."

M["Открыть окно настроек Baud Bag"] = "Abrir ventana de ajustes: Baud Bag"

M["Baud Bag - контейнеры сумок и банка.\nВключение - сразу; выключение режима сумок - после /reload.\n\nАвтор: "] = "Baud Bag: contenedores de bolsas y banco.\nLa activación es inmediata; al desactivar el modo de bolsas, /reload.\n\nAutor: "

M["Включить/выключить BigDebuffs"] = "Activar/desactivar BigDebuffs"

M["Отображает информацию о контролях на фреймах в виде иконок (Increases the debuff size of crowd control effects on the Blizzard raid frames).\n\nАвтор: "] = "Muestra el control de masas como iconos en los marcos.\n\nAutor: "

M["Включить/выключить BNetToast"] = "Activar/desactivar BNetToast"

M["Уведомления о входе/выходе друзей из Battle.net (BNet Toast).\n\nАвтор: "] = "Avisos de conexión/desconexión de amigos de Battle.net.\n\nAutor: "

M["Включить/выключить Cheese"] = "Activar/desactivar Cheese"

M["Покупка стака у торговца"] = "Comprar una pila completa al vendedor"

M["Покупать стак при клике с модификатором"] = "Comprar una pila completa con una tecla modificadora"

M["При клике по товару у торговца с зажатой выбранной клавишей покупать один полный стак предмета"] = "Haz clic en un artículo del vendedor mientras mantienes pulsada la tecla elegida para comprar una pila completa."

M["Визуальные алерты активации заклинаний (Cataclysm Visual Alerts).\n\nАвтор: "] = "Alertas visuales al activar hechizos.\n\nAutor: "

M["Включить/выключить CL_Fix"] = "Activar/desactivar CL_Fix"

M["Обходной путь для бага Combat Log, введенного в патче 2.4.X, счетчики урона должны работать правильно (Workaround for the Combat Log bug introduced in patch 2.4.X, damage meters should work properly now).\n\nАвтор: "] = "Solución al error del Combat Log del parche 2.4.X; los medidores de daño deberían funcionar bien.\n\nAutor: "

M["|cffff0000Обнаружена standalone-версия CompactRaidFrame.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: CompactRaidFrame.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff9900CompactRaidFrame:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900CompactRaidFrame:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия CompactRaidFrame.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: CompactRaidFrame.|r Desactívala en la lista de addons."

M["|cffff8080CompactRaidFrame:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080CompactRaidFrame:|r ajustes no disponibles. Revisa los errores de Lua."

M["Включить/выключить CompactRaidFrame. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar CompactRaidFrame. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Настройка"] = "Configurar"

M["Открыть панель профилей рейдовых фреймов"] = "Abrir el panel de perfiles de marcos de banda"

M["Компактные рейдовые фреймы (Classic Raid Frames).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Marcos de banda compactos (Classic Raid Frames).\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["|cff1784d1CompactRaidFrame_HealEx|r будет полностью выключен после перезагрузки (/reload)."] = "|cff1784d1CompactRaidFrame_HealEx|r se desactivará por completo tras /reload."

M["|cffff0000Обнаружена standalone-версия CompactRaidFrame_HealEx.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: CompactRaidFrame_HealEx.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["Включить/выключить CompactRaidFrame_HealEx. При выключении нужен /reload."] = "Activar/desactivar CompactRaidFrame_HealEx. Al desactivarlo hace falta /reload."

M["Входящее лечение, HoT и поглощения на компактных рейдовых фреймах.\nВключение - сразу; полное выключение - после /reload.\n\nАвтор: "] = "Sanación entrante, HoTs y absorciones en marcos de banda compactos.\nLa activación es inmediata; la desactivación total, tras /reload.\n\nAutor: "

M["Включить/выключить ElvUI NamePlates. Включение и выключение работают сразу."] = "Activar/desactivar ElvUI NamePlates. Activar y desactivar se aplican al momento."

M["Открыть настройки NamePlates"] = "Abrir ajustes de NamePlates"

M["Открыть окно настроек ElvUI NamePlates (/enp)"] = "Abrir ventana de ajustes: ElvUI NamePlates (/enp)"

M["ElvUI NamePlates - стилизация и настройка nameplates в стиле ElvUI.\nВключение и выключение работают сразу.\n\nКоманды: |cff1784d1/enp|r, |cff1784d1/elvnp|r, |cff1784d1/elvnameplates|r\n\nАвтор: "] = "ElvUI NamePlates: aspecto y opciones de nameplates al estilo ElvUI.\nActivar y desactivar se aplican al momento.\n\nComandos: |cff1784d1/enp|r, |cff1784d1/elvnp|r, |cff1784d1/elvnameplates|r\n\nAutor: "

M["|cffff0000Обнаружена standalone-версия EnhancedRaidFrames.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: EnhancedRaidFrames.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff9900EnhancedRaidFrames:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900EnhancedRaidFrames:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия EnhancedRaidFrames.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: EnhancedRaidFrames.|r Desactívala en la lista de addons."

M["|cffff8080EnhancedRaidFrames:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080EnhancedRaidFrames:|r ajustes no disponibles. Revisa los errores de Lua."

M["Включить/выключить EnhancedRaidFrames. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar EnhancedRaidFrames. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Открыть настройки Enhanced Raid Frames"] = "Abrir ajustes: Enhanced Raid Frames"

M["Индикаторы баффов и дебаффов на компактных рейдовых фреймах.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Indicadores de beneficios y perjuicios en marcos de banda compactos.\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["Включить/выключить FlashWindow"] = "Activar/desactivar FlashWindow"

M["Мигание окна игры при важных событиях (требует патч Wow.exe или FlashWindow() API).\n\nАвтор: "] = "Hace parpadear la ventana del juego en eventos importantes (hace falta un parche de Wow.exe o la API FlashWindow()).\n\nAutor: "

M["Включить/выключить GearScoreLite"] = "Activar/desactivar GearScoreLite"

M["Помогает быстро и легко оценить уровень экипировки игрока (GearScore).\n\nАвтор: "] = "Estima rápidamente el nivel de equipo de un jugador (GearScore).\n\nAutor: "

M["|cFFFFD700Команды:|r\n/gs player - Переключить отображение очков на игроках\n/gs item - Переключить отображение очков для предметов\n/gs level - Переключить информацию об уровне предметов\n/gs reset - Сбросить настройки GearScore по умолчанию\n/gs compare - Переключить отображение сравнительной информации между вами и целью"] = "|cFFFFD700Comandos:|r\n/gs player - Alternar puntuación en jugadores\n/gs item - Alternar puntuación en objetos\n/gs level - Alternar nivel de objeto\n/gs reset - Restablecer GearScore\n/gs compare - Alternar comparación contigo y el objetivo"

M["Включить/выключить IdTip"] = "Activar/desactivar IdTip"

M["Показывать при зажатии {SUI_MODIFIER}"] = "Mostrar al mantener {SUI_MODIFIER}"

M["Показывать ID только при зажатой клавише {SUI_MODIFIER}"] = "Mostrar ID solo al mantener {SUI_MODIFIER}"

M["|cffff0000Обнаружена standalone-версия InspectEquip.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: InspectEquip.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff9900InspectEquip:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900InspectEquip:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия InspectEquip.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: InspectEquip.|r Desactívala en la lista de addons."

M["|cffff8080InspectEquip:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080InspectEquip:|r ajustes no disponibles. Revisa los errores de Lua."

M["Включить/выключить InspectEquip. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar InspectEquip. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Открыть настройки InspectEquip"] = "Abrir ajustes: InspectEquip"

M["Открыть окно настроек InspectEquip (Interface -> AddOns -> InspectEquip)"] = "Abrir ventana de ajustes: InspectEquip (Interface -> AddOns -> InspectEquip)"

M["Показывает, откуда взята экипировка осматриваемых персонажей (или вашей).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Muestra de dónde sale el equipo inspeccionado (o el tuyo).\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["Сарыч (original - DarhangeR,Ardentvark)"] = "Sarych (original: DarhangeR, Ardentvark)"

M["Включить/выключить InternalCooldowns (таймеры перезарядки для аксессуаров/чар/особых камней)"] = "Activar/desactivar InternalCooldowns (temporizadores de abalorios/encantamientos/gemas especiales)"

M["Включить/выключить LevelUpDisplay"] = "Activar/desactivar LevelUpDisplay"

M["Отображение уведомлений о повышении уровня персонажа и питомца.\n\nАвтор: "] = "Avisos de subida de nivel del personaje y la mascota.\n\nAutor: "

M["|cffff0000Обнаружена standalone-версия LootClicker.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: LootClicker.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff9900LootClicker:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900LootClicker:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия LootClicker.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: LootClicker.|r Desactívala en la lista de addons."

M["|cffff8080LootClicker:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080LootClicker:|r ajustes no disponibles. Revisa los errores de Lua."

M["Включить/выключить LootClicker. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar LootClicker. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Открыть настройки LootClicker"] = "Abrir ajustes: LootClicker"

M["Открыть окно настроек LootClicker"] = "Abrir ventana de ajustes: LootClicker"

M["Автоматически нажимает кнопки при розыгрыше добычи.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Pulsa automáticamente los botones de tirada de botín.\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["\n\n|cFFFFD700Команды:|r /lootclicker или /lc"] = "\n\n|cFFFFD700Comandos:|r /lootclicker o /lc"

M["Включить/выключить LootHistory"] = "Activar/desactivar LootHistory"

M["Включить кнопку на вкладке loot"] = "Activar el botón en la pestaña de botín"

M["Добавить кнопку на вкладку loot для быстрого доступа к LootHistory"] = "Añadir un botón en la pestaña de botín para abrir LootHistory"

M["Отслеживает кулдауны врагов (Tracks enemy cooldowns).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Sigue los tiempos de reutilización enemigos.\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["|cffff0000Обнаружена standalone-версия Postal.|r Отключите её, чтобы использовать встроенную версию."] = "|cffff0000Se encontró una versión independiente: Postal.|r Desactívala para usar la versión integrada."

M["|cff1784d1Postal|r будет загружен после перезагрузки интерфейса (/reload)."] = "|cff1784d1Postal|r se cargará tras recargar la interfaz (/reload)."

M["|cff1784d1Postal|r будет выгружен после перезагрузки интерфейса (/reload)."] = "|cff1784d1Postal|r se descargará tras recargar la interfaz (/reload)."

M["|cffff9900Postal:|r аддон был выключен при загрузке интерфейса и будет включён после |cff1784d1/reload|r."] = "|cffff9900Postal:|r el addon estaba desactivado al cargar y se activará tras |cff1784d1/reload|r."

M["|cffff9900Postal:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900Postal:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия Postal.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: Postal.|r Desactívala en la lista de addons."

M["|cffff9900Postal:|r аддон был выключен при загрузке и станет доступен после |cff1784d1/reload|r."] = "|cffff9900Postal:|r el addon estaba desactivado al cargar y estará disponible tras |cff1784d1/reload|r."

M["|cffff8080Postal:|r embedded core не инициализирован. Проверьте Lua errors и выполните |cff1784d1/reload|r."] = "|cffff8080Postal:|r el núcleo integrado no está iniciado. Revisa errores de Lua y ejecuta |cff1784d1/reload|r."

M["Postal: настройки модулей - в выпадающем меню почтового ящика (кнопка со стрелкой справа вверху)."] = "Postal: los ajustes de módulos están en el menú del buzón (flecha arriba a la derecha)."

M["Включить/выключить Postal. Включение - сразу, если уже загружен; иначе /reload. Выключение - после /reload."] = "Activar/desactivar Postal. La activación es inmediata si ya está cargado; si no, /reload. La desactivación, tras /reload."

M["Открыть настройки Postal"] = "Abrir ajustes: Postal"

M["Открыть почтовый ящик - настройки Postal в меню справа вверху"] = "Abrir el buzón: los ajustes de Postal están arriba a la derecha"

M["Расширенная поддержка почтового ящика (Open All, Express, BlackBook и др.).\nВключение - сразу (если уже загружен); выключение - после /reload.\n\nНастройки модулей - в интерфейсе почтового ящика.\nБаза настроек: |cff1784d1Postal3DB|r.\nРежим загрузки: |cff1784d1"] = "Buzón mejorado (Open All, Express, BlackBook y más).\nLa activación es inmediata (si ya está cargado); la desactivación, tras /reload.\n\nLos ajustes de módulos están en la UI del buzón.\nVariables: |cff1784d1Postal3DB|r.\nModo de carga: |cff1784d1"

M["|r (strict embedded).\n\nАвтор: "] = "|r (strict embedded).\n\nAutor: "

M["Включить/выключить pretty_lootalert"] = "Activar/desactivar pretty_lootalert"

M["Смещать по Y при касте"] = "Desplazar en Y al lanzar"

M["Когда отображается полоса заклинания игрока, сдвигать всплывающие уведомления о луте по вертикали, чтобы не перекрывали кастбар"] = "Si la barra de lanzamiento del jugador está visible, desplaza los avisos de botín en vertical para no taparla"

M["Смещение Y при касте"] = "Desplazamiento Y al lanzar"

M["Дополнительный отступ по вертикали (пиксели), пока открыта полоса каста. Положительные значения сдвигают тосты выше, отрицательные - ниже."] = "Offset vertical extra (píxeles) mientras la barra de lanzamiento está abierta. Positivo sube los avisos, negativo los baja."

M["Включить/выключить pw_lossofcontrol"] = "Activar/desactivar pw_lossofcontrol"

M["Отображение длительности эффектов контроля (Loss of Control) на экране.\n\nАвтор: "] = "Muestra en pantalla la duración de Loss of Control.\n\nAutor: "

M["|cFFFFD700Команды:|r\n/loc - Настройка фрейма (перетаскивание, изменение размера)\n/locreset - Сброс позиции по умолчанию"] = "|cFFFFD700Comandos:|r\n/loc - Ajustar el marco (arrastrar, tamaño)\n/locreset - Restablecer la posición"

M["Musou, доработка Сарыч"] = "Musou, edición de Sarych"

M["Стиль окна"] = "Estilo de ventana"

M["Внешний вид RaidRoll. ElvUI - плоский скин; SarychUI - текстуры как у окна настроек SarychUI. Требуется /reload."] = "Apariencia de RaidRoll. ElvUI: piel plana; SarychUI: texturas como la ventana de ajustes de SarychUI. Requiere /reload."

M["Рейд-роллы, EPGP и окно лута (RaidRoll + RaidRoll_EPGP + RaidRoll_LootTracker).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Tiradas de banda, EPGP y ventana de botín (RaidRoll + RaidRoll_EPGP + RaidRoll_LootTracker).\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["|cff1784d1SarychUI Bags|r отключён. Для корректного возврата стандартных сумок нужен /reload."] = "|cff1784d1SarychUI Bags|r está desactivado. Hace falta /reload para restaurar las bolsas estándar."

M["|cffff0000Внимание:|r установлен полный |cff1784d1ElvUI|r - встроенная ElvUI-сумка недоступна."] = "|cffff0000Atención:|r está instalado |cff1784d1ElvUI|r completo: la bolsa ElvUI integrada no está disponible."

M["SarychUI Bags - объединённая сумка.\nВключение - сразу; выключение режима сумок - после /reload.\n\nАвтор: "] = "SarychUI Bags: bolsa combinada.\nLa activación es inmediata; al desactivar el modo de bolsas, /reload.\n\nAutor: "

M["|cffff0000Обнаружена standalone-версия SnowfallKeyPress.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: SnowfallKeyPress.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff9900SnowfallKeyPress:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900SnowfallKeyPress:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия SnowfallKeyPress.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: SnowfallKeyPress.|r Desactívala en la lista de addons."

M["|cffff8080SnowfallKeyPress:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080SnowfallKeyPress:|r ajustes no disponibles. Revisa los errores de Lua."

M["Включить/выключить SnowfallKeyPress. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar SnowfallKeyPress. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Открыть настройки SnowfallKeyPress"] = "Abrir ajustes: SnowfallKeyPress"

M["Открыть окно настроек SnowfallKeyPress (Interface -> AddOns)"] = "Abrir ventana de ajustes: SnowfallKeyPress (Interface -> AddOns)"

M["Модифицирует привязки клавиш для работы при нажатии, а не при отпускании.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Hace que las teclas se activen al pulsar, no al soltar.\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["Jerry (Kader Edition), доработка Сарыч"] = "Jerry (Kader Edition), edición de Sarych"

M["|cffff9900Talented:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900Talented:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["Включить/выключить Talented. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar Talented. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Внешний вид Talented. ElvUI - плоский скин; SarychUI - текстуры как у окна настроек SarychUI. Требуется /reload."] = "Apariencia de Talented. ElvUI: piel plana; SarychUI: texturas como la ventana de ajustes de SarychUI. Requiere /reload."

M["Декоративная полоса заголовка из текстуры трекера заданий (Dragonflight), как у сумок SarychUI."] = "Barra de título decorativa con la textura del rastreador de misiones de Dragonflight, como las bolsas de SarychUI."

M["Масштаб окна Talented (1.0 = 100%)."] = "Escala de la ventana de Talented (1.0 = 100%)."

M["Открыть настройки Talented"] = "Abrir ajustes: Talented"

M["Открыть окно настроек Talented"] = "Abrir ventana de ajustes: Talented"

M["Редактор шаблонов талантов (The Talent Template Editor).\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Editor de plantillas de talentos.\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["|cffff0000Обнаружена standalone-версия TrufiGCD.|r Отключите её в списке аддонов, чтобы использовать встроенную версию SarychUI."] = "|cffff0000Se encontró una versión independiente: TrufiGCD.|r Desactívala en la lista de addons para usar la versión integrada de SarychUI."

M["|cffff9900TrufiGCD:|r сначала включите аддон в |cff1784d1Настройки -> Аддоны|r."] = "|cffff9900TrufiGCD:|r activa primero el addon en |cff1784d1Ajustes -> AddOns|r."

M["|cffff0000Обнаружена standalone-версия TrufiGCD.|r Отключите её в списке аддонов."] = "|cffff0000Se encontró una versión independiente: TrufiGCD.|r Desactívala en la lista de addons."

M["|cffff8080TrufiGCD:|r настройки недоступны. Проверьте Lua errors."] = "|cffff8080TrufiGCD:|r ajustes no disponibles. Revisa los errores de Lua."

M["Включить/выключить TrufiGCD. При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar TrufiGCD. Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Открыть настройки TrufiGCD"] = "Abrir ajustes: TrufiGCD"

M["Открыть окно настроек TrufiGCD (/tgcd)"] = "Abrir ventana de ajustes: TrufiGCD (/tgcd)"

M["Показывает очередь последних использованных заклинаний.\nВключение - сразу; выключение из списка Модификаций - после /reload.\n\nАвтор: "] = "Muestra una cola de los últimos hechizos usados.\nLa activación es inmediata; se quita de AddOns tras /reload.\n\nAutor: "

M["Включить/выключить UnitFrameLayers"] = "Activar/desactivar UnitFrameLayers"

M["Включить/выключить UnitFrameLayers. При выключении нужен /reload."] = "Activar/desactivar UnitFrameLayers. Al desactivarlo hace falta /reload."

M["Включить/выключить цвет полосы здоровья в цвет класса игрока"] = "Activar/desactivar el color de clase en la barra de salud"

M["ui.player_class_color_for_the_health_bar_d7b38a12"] = "Jugador: color de clase en la barra de salud"

M["Включить/выключить цвет полосы здоровья игрока в цвет класса"] = "Activar/desactivar el color de clase en la barra de salud del jugador"

M["ui.health_bar_color_0f25c3be"] = "Color de la barra de salud"

M["ui.class_color_for_health_bar_820c8c62"] = "Color de clase para la barra de salud"

M["Для работы требуется включённый UnitFrameLayers во вкладке Аддоны."] = "Requiere UnitFrameLayers activado en la pestaña AddOns."

M["ui.colors_the_target_focus_and_other_players_health_940bdce5"] = "Colorea la barra de salud de objetivo/foco (y otros jugadores) con el color de clase en lugar de verde."

M["Окрашивает полосу здоровья цели/фокуса (и других игроков) в цвет класса вместо зелёной. Требует UnitFrameLayers."] = "Colorea la barra de salud de objetivo/foco (y otros jugadores) con el color de clase en lugar de verde. Requiere UnitFrameLayers."

M["ui.colors_the_player_health_bar_by_class_if_disable_6dce8ef0"] = "Colorea la barra de salud del jugador con el color de clase. Si está desactivado, permanece verde."

M["|cff1784d1UnitFrameLayers|r будет полностью выключен после перезагрузки (/reload)."] = "|cff1784d1UnitFrameLayers|r se desactivará por completo tras recargar la interfaz (/reload)."

M["Добавление анимации и текстур предикт лечения / абсорба и т.д. к стандартным blizz-frames.\n\nАвтор: "] = "Añade animaciones y texturas de sanación/absorción entrante a los marcos estándar de Blizzard.\n\nAutor: "

M["Добавление анимации и текстур предикт лечения / абсорба и т.д. к стандартным blizz-frames.\nВключение - сразу; полное выключение - после /reload.\n\nНастройки цвета полосы здоровья по классу: SarychUI → Фреймы → Внешний вид → Фреймы.\n\nАвтор: "] = "Añade animaciones y texturas de sanación/absorción entrante a los marcos estándar de Blizzard.\nLa activación es inmediata; la desactivación completa requiere /reload.\n\nAjustes de color de clase de la barra de salud: SarychUI → Marcos → Apariencia → Marcos.\n\nAutor: "

M["Добавление анимации и текстур предикт лечения / абсорба и т.д. к стандартным blizz-frames.\n\nНастройки цвета полосы здоровья по классу: SarychUI → Фреймы → Внешний вид → Фреймы.\n\nАвтор: "] = "Añade animaciones y texturas de sanación/absorción entrante a los marcos estándar de Blizzard.\n\nAjustes de color de clase de la barra de salud: SarychUI → Marcos → Apariencia → Marcos.\n\nAutor: "

M["будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "se quitará de Interfaz -> AddOns tras /reload."

M["Включить/выключить Addon List (список модификаций в игровом меню)"] = "Activar/desactivar Addon List (lista de addons en el menú del juego)"

M["|cff1784d1Auctionator|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1Auctionator|r se quitará de Interfaz -> AddOns tras /reload."

M["Включить/выключить Bagnon FT (хранит информацию об инвентаре персонажей и показывает тултипы)"] = "Activar/desactivar Bagnon FT (guarda el inventario y muestra tooltips)"

M["Включить Baud Bag как режим сумок. Включение - сразу; при выключении нужен /reload для корректного возврата сумок."] = "Activar Baud Bag como modo de bolsas. La activación es inmediata; al desactivar hace falta /reload para restaurar las bolsas."

M["|cff1784d1CompactRaidFrame|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1CompactRaidFrame|r se quitará de Interfaz -> AddOns tras /reload."

M["|cff1784d1EnhancedRaidFrames|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1EnhancedRaidFrames|r se quitará de Interfaz -> AddOns tras /reload."

M["|cff1784d1InspectEquip|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1InspectEquip|r se quitará de Interfaz -> AddOns tras /reload."

M["|cff1784d1LootClicker|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1LootClicker|r se quitará de Interfaz -> AddOns tras /reload."

M["|cff1784d1RaidRoll|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1RaidRoll|r se quitará de Interfaz -> AddOns tras /reload."

M["Включить/выключить RaidRoll (включая EPGP и Loot Tracker). При выключении нужен /reload, чтобы убрать пункт из «Интерфейс -> Модификации»."] = "Activar/desactivar RaidRoll (incluye EPGP y Loot Tracker). Al desactivarlo hace falta /reload para quitar la entrada de Interfaz -> AddOns."

M["Включить SarychUI Bags как режим сумок. Включение - сразу; при выключении нужен /reload для корректного возврата сумок."] = "Activar SarychUI Bags como modo de bolsas. La activación es inmediata; al desactivar hace falta /reload para restaurar las bolsas."

M["|cff1784d1SnowfallKeyPress|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1SnowfallKeyPress|r se quitará de Interfaz -> AddOns tras /reload."

M["|cff1784d1Talented|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1Talented|r se quitará de Interfaz -> AddOns tras /reload."

M["|cff1784d1TrufiGCD|r будет убран из «Интерфейс -> Модификации» после перезагрузки (/reload)."] = "|cff1784d1TrufiGCD|r se quitará de Interfaz -> AddOns tras /reload."

M["Элита"] = "Élite"

-- Castbar

M["ui.cast_bar_f9f01465"] = "Barra de lanzamiento"

M["ui.settings_for_player_target_and_focus_cast_bars_761b073e"] = "Ajustes de las barras de lanzamiento del jugador, el objetivo y el foco."

M["ui.enable_or_disable_the_cast_bar_module_427a9b60"] = "Activar o desactivar el módulo Barra de lanzamiento."

M["ui.cast_bar_type_54a6b97c"] = "Tipo de barra de lanzamiento"

M["Выбор"] = "Elección"

M["ui.classic_wow_cast_bars_or_dragonflight_artwork_ch_3cbe3d83"] = "Barras clásicas de WoW o el aspecto de Dragonflight. Cambiar el tipo requiere /reload."

M["Тип кастбара изменён. Для безопасного применения требуется перезагрузка интерфейса."] = "El tipo de barra de lanzamiento ha cambiado. Recarga la interfaz para aplicarlo de forma segura."

M["ui.cffffd700warning_r_changing_the_cast_bar_type_re_e4466ce0"] = "|cFFFFD700Atención:|r Tras cambiar el tipo de barra de lanzamiento hay que recargar la interfaz."

M["Открыть настройки кастбара Dragonflight."] = "Abrir los ajustes de la barra de lanzamiento de Dragonflight."

M["ui.cast_bars_3981d22b"] = "Barras de lanzamiento"

M["ui.dragonflight_cast_bar_scale_fe0381dc"] = "Escala de la barra de lanzamiento Dragonflight del jugador. No afecta al objetivo ni al foco."

M["ui.player_timer_26e9a94a"] = "Temporizador del jugador"

M["ui.horizontal_offset_of_the_player_timer_from_its_c_907abb0a"] = "Desplazamiento horizontal del temporizador del jugador respecto a su posición actual."

M["ui.vertical_offset_of_the_player_timer_from_its_cur_b5978d49"] = "Desplazamiento vertical del temporizador del jugador respecto a su posición actual."

M["ui.castbar_tick_marks"] = "Marcas de pulsos de hechizos"

M["ui.show_castbar_tick_marks"] = "Mostrar marcas de pulsos"

M["ui.vertical_tick_marks_on_channeled_spells_same_ide_1110cd00"] = "Marcas verticales de ticks en hechizos canalizados (como en Gnosis)."

M["ui.show_ticks_on_player_target_and_focus_channeled__134fb19e"] = "Mostrar ticks en las canalizaciones del jugador, el objetivo y el foco."

M["ui.ticks_on_the_player_cast_bar_f635e56e"] = "Ticks en la barra del jugador"

M["ui.ticks_on_the_target_cast_bar_bb2f0d31"] = "Ticks en la barra del objetivo"

M["ui.ticks_on_the_focus_cast_bar_988f412a"] = "Ticks en la barra del foco"

M["ui.tick_color_65da6335"] = "Color de los ticks"

M["ui.color_of_the_vertical_tick_marks_on_the_channel__4b22d224"] = "Color de las marcas verticales en la barra de canalización."

M["ui.width_of_each_vertical_tick_mark_2725e403"] = "Ancho de cada marca vertical."

-- Player resources

M["ui.personal_resource_display_5b847318"] = "Indicador personal de recursos"

M["ui.enable_or_disable_the_personal_resource_display__1acaf832"] = "Activar o desactivar la extensión Indicador personal de recursos."

M["Ресурсы игрока"] = "Recursos del jugador"

M["ui.compact_health_and_power_plate_runes_totems_and__bff83782"] = "Placa compacta de salud y poder, runas, tótems e indicador de escudo."

M["ui.enable_module_b623b573"] = "Activar módulo"

M["Включить или выключить модуль «Ресурсы игрока»."] = "Activar o desactivar el módulo Recursos del jugador."

M["Тестовый вариант. Пока работает только на WoWCircle Fun, за Альянс."] = "Versión de prueba. Por ahora solo funciona en WoWCircle Fun, bando de la Alianza."

M["Для WoWCircle Fun, Альянс."] = "Para WoWCircle Fun, Alianza."

M["ui.player_panel_b1ae4ece"] = "Panel del jugador"

M["ui.when_to_show_the_player_panel_2b5d34a4"] = "Cuándo mostrar el panel del jugador."

M["Только при изменении значений"] = "Solo al cambiar los valores"

M["Всегда показывать"] = "Mostrar siempre"

M["Время исчезновения"] = "Tiempo de desvanecimiento"

M["Секунды до скрытия, когда здоровье снова полное и нет боя."] = "Segundos hasta ocultarse cuando la salud vuelve a estar llena y no hay combate."

M["ui.power_bar_9f6484fc"] = "Barra de poder"

M["Включить полосу ресурса"] = "Activar barra de poder"

M["Мана, ярость, энергия или сила рун под полосой здоровья."] = "Maná, ira, energía o poder rúnico bajo la barra de salud."

M["Высота полосы ресурса"] = "Altura de la barra de poder"

M["ui.bar_text_f44fcc14"] = "Texto de las barras"

M["Показывать текст на индикаторах"] = "Mostrar números en las barras"

M["Числа здоровья и ресурса на полосах."] = "Números de salud y poder en las barras."

M["ui.value_type_b71b2a2e"] = "Tipo de valores"

M["ui.text_position_2185be4f"] = "Posición del texto"

M["ui.where_to_place_the_numbers_on_the_bar_5ff343cb"] = "Dónde colocar los números en la barra."


M["Включить анимацию"] = "Activar animación"

M["Предикт лечения, щиты, анимация потери HP и эффекты полосы ресурса (как на стандартном фрейме)."] = "Predicción de sanación, escudos, animación de pérdida de PS y efectos de la barra de poder (como en el marco predeterminado)."

M["ui.size_and_position_890068de"] = "Tamaño y posición"

M["ui.panel_size_e70a0732"] = "Tamaño del panel"

M["ui.width_a97d46cd"] = "Ancho"

M["ui.height_cc838507"] = "Alto"

M["Высота полосы здоровья"] = "Altura de la barra de salud"

M["ui.change_player_panel_position_821bce78"] = "Cambiar la posición del panel del jugador"

M["ui.change_shield_indicator_position_eb1e7134"] = "Cambiar la posición del indicador de escudo"

M["ui.change_rune_position_edc68a8e"] = "Cambiar la posición de las runas"

M["ui.change_totem_position_24afc17e"] = "Cambiar la posición de los tótems"

M["ui.allow_moving_the_element_on_the_x_and_y_axes_63566fea"] = "Permitir mover el elemento en los ejes X e Y."

M["ui.show_a_frame_and_window_to_drag_the_element_7ac0597e"] = "Mostrar un marco y una ventana para arrastrar el elemento."

M["Полосы рун с таймерами. Видимость совпадает с «Отображением» панели игрока."] = "Barras de runas con temporizadores. La visibilidad sigue el ajuste Mostrar del panel del jugador."

M["ui.rune_colors_adb15a03"] = "Colores de runas"

M["Иконки тотемов; ПКМ уничтожает тотем. Видимость совпадает с «Отображением» панели игрока."] = "Iconos de tótems; clic derecho destruye el tótem. La visibilidad sigue el ajuste Mostrar del panel del jugador."

M["Панели"] = "Barras"

M["Удалить панель"] = "Quitar barra"

M["Транспорт"] = "Vehículo"

M["Показывать полосу"] = "Mostrar barra"

M["Приглушение"] = "Atenuar"

M["Показывать панель"] = "Mostrar barra"

M["ui.show_d61d6efc"] = "Mostrar"

M["Всегда"] = "Siempre"

M["В бою"] = "En combate"

M["Левая кнопка"] = "Botón izquierdo"

M["Правая кнопка"] = "Botón derecho"

M["Средняя кнопка"] = "Botón central"

M["Выберите цвет; альфа регулирует интенсивность эффекта."] = "Elige un color; el alfa controla la intensidad del efecto."

M["Цвет и интенсивность"] = "Color e intensidad"

M["Клавиша не назначена"] = "Sin tecla"

M["Отменить"] = "Cancelar"

M["Опыт"] = "Experiencia"

M["Отдых"] = "Descanso"

M["Репутация"] = "Reputación"

M["Отступ"] = "Espaciado"

M["ui.position_a70a9ff4"] = "Posición"

M["По проценту здоровья"] = "Por porcentaje de salud"

M["Свой цвет"] = "Color propio"

M["Используется при режиме «Свой цвет»."] = "Se usa con el modo Color propio."

M["Отступ между полосами"] = "Espacio entre barras"

M["ui.shield_indicator_5157898b"] = "Indicador de escudo"

M["Проценты"] = "Porcentaje"

M["Текущее здоровье"] = "Salud actual"

M["ui.runes_9c7a204d"] = "Runas"

M["ui.totems_724bc4cf"] = "Tótems"

M["Ширина руны"] = "Ancho de runa"

M["Высота руны"] = "Alto de runa"

M["Иконки рун"] = "Iconos de runas"

M["Символ руны по центру полосы; серый, пока руна восстанавливается."] = "Símbolo de la runa en el centro de la barra; gris mientras se recarga."

M["Вспышка готовности"] = "Destello de listo"

M["Короткая вспышка, когда руна готова или становится руной смерти."] = "Destello corto cuando una runa está lista o se convierte en runa de muerte."

M["Таймер"] = "Temporizador"

M["Секунды до готовности руны."] = "Segundos hasta que la runa esté lista."

M["Размер шрифта таймера"] = "Tamaño de fuente del temporizador"

M["Кровь"] = "Sangre"

M["Нечестивость"] = "Profano"

M["Лёд"] = "Escarcha"

M["Смерть"] = "Muerte"

M["Руны, превращённые в руны смерти."] = "Runas convertidas en runas de muerte."

M["Пустая"] = "Vacía"

M["Руны на перезарядке."] = "Runas en reutilización."

M["Полоса пульса тотема"] = "Barra de pulso del tótem"

M["Полоса над пульсирующими тотемами (Tremor, Earthbind, Cleansing, Magma, Healing Stream, Stoneclaw, Mana Tide) до следующего пульса."] = "Barra sobre los tótems que pulsan (Tremor, Earthbind, Cleansing, Magma, Healing Stream, Stoneclaw, Mana Tide) hasta el siguiente pulso."

M["Высота полосы пульса"] = "Altura de la barra de pulso"

M["Цвет полосы пульса"] = "Color de la barra de pulso"

M["Клик насквозь"] = "Clic a través"

M["Иконки не перехватывают клики мыши."] = "Los iconos no capturan clics del ratón."

M["Мана в обликах"] = "Maná en formas"

M["Тонкая полоса маны в облике медведя или кошки."] = "Barra fina de maná en forma de oso o felina."

M["Иконка экипированного щита рядом с панелью игрока."] = "Icono del escudo equipado junto al panel del jugador."

M["ui.bar_type_34b0f3c3"] = "Tipo de barras"

M["Стандартный интерфейс Blizzard (BFA)"] = "Clásicas BFA"

M["Классические панели WoW или классическая раскладка с оформлением BFA. Для смены типа требуется /reload."] = "Barras clásicas de WoW o diseño clásico con el aspecto de BFA. Cambiar el tipo requiere /reload."

M["Тип панелей изменён. Для безопасного применения раскладки требуется перезагрузка интерфейса."] = "El tipo de barras ha cambiado. Recarga la interfaz para aplicar el diseño de forma segura."

M["ui.hide_bags_and_micro_menu_background_27874e6c"] = "Ocultar fondo de bolsas y micromenú"

M["ui.hides_the_decorative_bfa_tray_behind_the_bags_an_d034b8ee"] = "Oculta el fondo decorativo de BFA detrás de las bolsas y el micromenú."

M["ui.cffffd700warning_r_changing_the_bar_type_require_330931fc"] = "|cFFFFD700Atención:|r Tras cambiar el tipo de barras hay que recargar la interfaz."

M["Расширяет кликабельную зону вверх, чтобы наведение/клик по имени над полосой здоровья тоже выбирали юнита. При включении неймплейт немного опускается вниз, так как происходит компенсация кликабельной зоны."] = "Amplía el área clicable hacia arriba para que al pasar o hacer clic en el nombre encima de la barra de salud también se seleccione la unidad. Al activarlo, el nameplate baja un poco, porque se compensa la zona clicable."

M["Убрать затенение в баффах/дебаффах персонажа"] = "Quitar el oscurecimiento en beneficios/perjuicios del personaje"

M["Не затемнять обводку аур персонажа (SUI → Ауры → Ауры персонажа). Ауры цели, фокуса и рейда не меняются."] = "No oscurecer el borde de las auras del personaje (SUI → Auras → Auras del personaje). Las auras de objetivo, foco y banda no cambian."



-- Transfer (Profiles tab)

M["Перенос"] = "Transferencia"

M["Переносит настройки игры на другой аккаунт или персонажа текстовой строкой, как профиль: макросы, панели команд, назначение клавиш, настройки игры, окна чата, друзей."] = "Transfiere la configuración del juego a otra cuenta o personaje como una cadena de texto, como un perfil: macros, barras de acción, teclas, opciones del juego, ventanas de chat, amigos."

M["Что скопировать"] = "Qué copiar"

M["Выбрать всё"] = "Seleccionar todo"

M["Отметить или снять все категории."] = "Marcar o desmarcar todas las categorías."

M["Панели команд"] = "Barras de acción"

M["Назначение клавиш"] = "Teclas"

M["Настройки интерфейса"] = "Opciones de interfaz"

M["Камера и мышь"] = "Cámara y ratón"

M["Графика"] = "Gráficos"

M["Звук"] = "Sonido"

M["Окна чата"] = "Ventanas de chat"

M["Друзья"] = "Amigos"

M["Список игнорирования"] = "Lista de ignorados"

M["Игровые макросы аккаунта и персонажа. Макросы с тем же именем перезаписываются."] = "Macros de juego de la cuenta y del personaje. Los macros con el mismo nombre se sobrescriben."

M["Игровые макросы аккаунта и персонажа. Если имена и текст уже совпадают, ничего не меняется. Иначе все старые макросы удаляются и записываются заново."] = "Macros de juego de la cuenta y del personaje. Si el nombre y el texto ya coinciden, no cambia nada. Si no, se borran todos los macros antiguos y se escriben los importados."

M["Все текущие макросы — общие и персонажа — будут удалены и заменены макросами из импорта."] = "Todos los macros actuales, de la cuenta y del personaje, se eliminarán y se sustituirán por los del importado."

M["Заклинания, предметы, макросы, транспорт и комплекты экипировки во всех ячейках панелей команд. Чего у персонажа нет, остаётся пустым."] = "Hechizos, objetos, macros, monturas y conjuntos de equipo en cada ranura de las barras. Lo que el personaje no tenga queda vacío."

M["Все назначения клавиш, включая клавиши кнопок панелей, заклинаний и макросов. Импортируются в набор «Для этого персонажа» и заменяют его текущие назначения."] = "Todas las asignaciones, incluidas las barras de acción, hechizos y macros. Se importan en el conjunto específico del personaje y reemplazan sus asignaciones actuales."

M["Настройки игры: текст боя, имена, индикаторы здоровья, текст состояния, автодобыча и остальные параметры раздела «Интерфейс»."] = "Opciones del juego: texto de combate, nombres, placas, texto de estado, botín automático y el resto de Interfaz."

M["Дальность, скорость и сглаживание камеры, скорость и инверсия мыши."] = "Distancia, velocidad y suavizado de cámara, velocidad e inversión del ratón."

M["Настройки видео, кроме разрешения, оконного режима и графического API. Некоторые вступают в силу только после перезапуска клиента."] = "Opciones de vídeo excepto resolución, modo ventana y API gráfica. Algunas solo tras reiniciar el cliente."

M["Громкость и настройки звука, кроме устройства вывода."] = "Volúmenes y opciones de sonido excepto el dispositivo de salida."

M["Положение и размеры окон, порядок вкладок, типы сообщений, шрифты, фон, цвета и оформление чата. Подписки на каналы остаются у персонажа."] = "Posición y tamaño de las ventanas, orden de las pestañas, tipos de mensaje, fuentes, fondos, colores y aspecto del chat. El personaje conserva sus suscripciones a canales."

M["Друзья с заметками. Только добавляет друзей, никого не удаляет."] = "Amigos con notas. Solo añade amigos, no elimina a nadie."

M["Игнорируемые игроки. Только добавляет, никого не удаляет."] = "Jugadores ignorados. Solo añade, no elimina a nadie."

M["Экспорт"] = "Exportar"

M["Импорт"] = "Importar"

M["Закрыть"] = "Cerrar"

M["Показать выбранные настройки этого персонажа строкой для копирования."] = "Mostrar la configuración seleccionada de este personaje como una cadena para copiar."

M["Вставьте строку настроек, посмотрите, что в ней есть, и выберите, что применить. Каждая применённая категория заменяет текущие настройки этой категории."] = "Pega una cadena de configuración, mira qué contiene y elige qué aplicar. Cada categoría aplicada sustituye la actual."

M["Вставьте строку настроек выше."] = "Pega una cadena de configuración arriba."

M["Настройки %s:"] = "Configuración de %s:"

M["Экспорт настроек: %s"] = "Exportar configuración: %s"

M["Импорт настроек"] = "Importar configuración"

M["Применить настройки %s: %s? Текущие настройки этих категорий будут заменены."] = "¿Aplicar la configuración de %s: %s? Se sustituirá la configuración actual de estas categorías."

M["перезагрузите интерфейс, чтобы всё применилось"] = "recarga la interfaz para aplicar todo"

M["ничего не отмечено для копирования"] = "nada seleccionado para copiar"

M["это не строка настроек SarychUI"] = "no es una cadena de configuración de SarychUI"

M["повреждённая строка"] = "cadena mal formada"

M["повреждённые данные"] = "datos corruptos"

M["несовпадение контрольной суммы"] = "checksum no coincide"

M["повреждённая строка настроек"] = "cadena de configuración mal formada"

M["нельзя импортировать настройки в бою"] = "no se puede importar la configuración en combate"

M["импортированы настройки %s:"] = "configuración importada de %s:"

M["%s: %d, пропущено %d"] = "%s: %d, omitidos %d"

M["%s: %d"] = "%s: %d"

M["модуль Перенос не загружен"] = "El módulo Transferencia no está cargado"

M["ошибка экспорта:"] = "error de exportación:"

M["ошибка импорта:"] = "error de importación:"

SarychUI.RegisterUIMap("esES", M)

end



SarychUI.RegisterUIMap("esES", {

    ["ui.arena_frame_settings_aca20932"] = "Configuración del marco de arena",

    ["ui.boss_notification_message_frame_06f631c4"] = "Marco de mensaje de notificación del jefe",

    ["ui.cast_bar_f9f01465"] = "Barra de lanzamiento",

    ["ui.cast_bar_type_54a6b97c"] = "Tipo de barra de lanzamiento",

    ["ui.cast_bars_3981d22b"] = "Barras de lanzamiento",

    ["ui.combat_text_on_frames_54ab9429"] = "Texto de combate en marcos.",

    ["ui.frames_ce7f103c"] = "Marcos",

    ["ui.options_432b603aca"] = "Activar animaciones de chat personalizadas",

    ["ui.options_4f987accd8"] = "5 |cff00ff00(activado)|r",

    ["ui.options_5e97f7923b"] = "Auras de marcos",

    ["ui.options_622574d516"] = "No",

    ["ui.options_733f10ff49"] = "Activar posición personalizada de la ventana de descripciones",

    ["ui.options_7616685b4b"] = "Puntos de combo en el marco de foco",

    ["ui.options_957dfa1dec"] = "Debajo del marco",

    ["ui.options_a60b4b83b2"] = "Sí",

    ["ui.options_ae2c4d3893"] = "Spam de botín",

    ["ui.options_c6ef888107"] = "3 |cff00ff00(activado)|r",

    ["ui.options_cf5fc9adb7"] = "Marco del jugador",

    ["ui.options_e523c10e4c"] = "Desconectados en hermandad",

    ["ui.options_e7691c3322"] = "Placas de enemigos",

    ["ui.options_f191b65fd4"] = "2 |cff00ff00(activado)|r",

    ["ui.text_626eb562"] = "Condiciones de anclaje",

    ["ui.text_f19b13c1"] = "Configuración de marcos",

})



SarychUI.RegisterUIMap("esES", {

    ["Чёрный список"] = "Lista negra",

    ["Первое нажатие показывает ауры из чёрных списков персонажа, обычных и групповых рамок, повторное снова скрывает их. Списки сохраняются."] = "Pulsa una vez para mostrar las auras de las listas negras del personaje y de los marcos de unidad y grupo; pulsa de nuevo para ocultarlas. Las listas se conservan.",

    ["Клавиша показа / скрытия"] = "Tecla para mostrar / ocultar",

    ["Переключает только баффы и дебаффы из чёрных списков персонажа, обычных и групповых рамок."] = "Solo alterna beneficios y perjuicios de las listas negras del personaje y de los marcos de unidad y grupo.",

})



SarychUI.RegisterUIMap("esES", {

    ["Введите целый положительный ID ауры."] = "Introduce un ID de aura entero positivo.",

    ["Профиль недоступен."] = "Perfil no disponible.",

    ["Эта аура уже добавлена (все ранги)."] = "Esta aura ya está en la lista (todos los rangos).",

    ["Исключения консолидации"] = "Excepciones de agrupación",

    ["ID ауры"] = "ID del aura",

    ["Неизвестная аура"] = "Aura desconocida",

    ["Чёрный список баффов"] = "Lista negra de beneficios",

    ["Чёрный список дебаффов"] = "Lista negra de perjuicios",

    ["Баффы"] = "Beneficios",

    ["Дебаффы"] = "Perjuicios",

    ["Консолидация аур"] = "Agrupación de auras",

    ["Стандартное объединение баффов. Синхронизировано с настройкой оригинального интерфейса."] = "Agrupación estándar de beneficios. Sincronizada con el ajuste de la interfaz original.",

    ["Свои ауры из этого списка тоже помещаются в консолидацию. Один ID включает все ранги с тем же названием."] = "Tus propias auras de esta lista también se agrupan. Un ID incluye todos los rangos con el mismo nombre.",

    ["Объединять только чужие баффы"] = "Agrupar solo beneficios ajenos",

    ["Объединяет чужие баффы и баффы с неизвестным источником. Баффы, источник которых определён как вы или ваш питомец, остаются снаружи."] = "Agrupa beneficios ajenos o de origen desconocido. Los beneficios identificados como tuyos o de tu mascota quedan fuera.",

    ["Не показывать у себя"] = "Ocultar en tu propio marco",

    ["Не показывать в рейдовых подземельях"] = "Ocultar en instancias de banda",

})



SarychUI.RegisterUIMap("esES", {

    ["Параметры недоступны в бою."] = "Las opciones no están disponibles en combate.",

    ["Настройки недоступны в бою."] = "Los ajustes no están disponibles en combate.",

    ["Отслеживание аур ещё не инициализировано."] = "El seguimiento de auras aún no se ha inicializado.",

})



SarychUI.RegisterUIMap("esES", {

    ["Свечение при активации"] = "Brillo de activación",

    ["Длительность цикла свечения"] = "Duración del ciclo de brillo",

})



SarychUI.RegisterUIMap("esES", { ["Скрыть"] = "Ocultar" })



SarychUI.RegisterUIMap("esES", {

    ["ui.options_ea65534c79"] = "Excepciones",

    ["ui.common.hide"] = "Ocultar",

    ["ui.chat.prefix_help"] = "Sustituye el texto mostrado en los nuevos mensajes por el valor del campo. Se conservan el remitente y el mensaje. Déjalo vacío para usar el texto predeterminado. Guarda con OK.",

    ["ui.chat.channel_number_hint"] = " %1 es el número del canal.",

    ["ui.group_frames.name_font_enabled"] = "Cambiar tamaño de los nombres",

    ["ui.group_frames.name_font_enabled_desc"] = "Permite ajustar el tamaño de los nombres. Al desactivarlo se usa el tamaño 10 y se conserva el valor elegido.",

    ["ui.group_frames.name_font_size"] = "Tamaño del nombre de los jugadores",

    ["ui.unit_frames.threat_percent"] = "Porcentaje de amenaza",

    ["ui.group_frames.snap_to_panel"] = "Ajustar al panel rápido",

    ["ui.group_frames.only_my_timed_buffs"] = "Solo mis beneficios temporales",
    ["ui.group_frames.show_targets"] = "Mostrar objetivos del grupo",
    ["ui.arena.show_target"] = "Mostrar objetivo",
    ["ui.group_frames.full_health_muted"] = "Desaturar con la salud llena",

    ["ui.group_frames.full_health_dimming"] = "Atenuación adicional",

    ["ui.group_frames.full_health_dimming_amount"] = "Atenuación de las barras",

    ["ui.group_frames.full_health_dimming_desc"] = "Atenúa más las barras de salud y recurso con un 99–100% de salud. El 0% mantiene la desaturación habitual; el 100% deja las barras negras. La atenuación por distancia se combina con este efecto.",

    ["ui.group_frames.full_health_muted_desc"] = "Con un 99–100% de salud, desatura y atenúa las barras de salud y recurso. Por debajo del 99%, restaura los colores normales de ambas barras, sin importar la cantidad de recurso.",

    ["ui.group_frames.dispel_exceptions_desc"] = "Muestra los perjuicios indicados aunque no puedas disiparlos.",

    ["ui.addon_purpose.inspectequip"] = "Muestra las fuentes del equipo, los niveles de objeto y los encantamientos que faltan en las ventanas de personaje e inspección.",

    ["ui.inspectequip.standalone"] = "InspectEquip: desactiva el addon independiente antes de activar la versión integrada.",

    ["ui.addon_purpose.clique"] = "Lanza hechizos y macros al hacer clic en los marcos de unidad.",

    ["ui.addon_purpose.auctionator"] = "Ayuda a comprar y vender objetos en la casa de subastas.",

    ["ui.addon_purpose.baspammer"] = "Envía automáticamente los mensajes configurados al chat.",

    ["ui.addon_purpose.postal"] = "Facilita el envío y la recogida del correo.",

    ["ui.addon_purpose.purgeatory"] = "Muestra los efectos mágicos disipados y robados.",

    ["ui.addon_purpose.raidroll"] = "Ayuda a sortear botín y registrar las tiradas.",

    ["ui.addon_purpose.snowfall"] = "Activa las facultades al pulsar una tecla.",

    ["ui.addon_purpose.trufigcd"] = "Muestra las facultades usadas recientemente.",

    ["ui.cooldowns.proc_glow"] = "Brillo de activación",

    ["ui.glow.start_animation"] = "Animación de inicio",
    ["ui.cooldowns.glow_cycle_duration"] = "Duración del ciclo de brillo",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.combat.safe_zone"] = "Zona segura",

    ["ui.combat.respect_safe_zone"] = "Tener en cuenta la zona segura",

    ["ui.combat.ignore_safe_zone"] = "Ignorar",

})



SarychUI.RegisterUIMap("esES", { ["ui.minimap.change_scale"] = "Cambiar la escala del minimapa" })



SarychUI.RegisterUIMap("esES", {

    ["ui.alt_0a202e3b"] = "Mostrar solo con {SUI_MODIFIER}",

    ["ui.alt_b8ac4fd2"] = "Mostrar los propietarios del objeto en la descripción solo al mantener pulsado {SUI_MODIFIER}.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.frame.class_icon_offsets_other"] = "Todos excepto el jugador",

    ["ui.frame.class_icon_offsets_player"] = "Jugador",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.text_238254c1"] = "Desplazamiento horizontal del icono de clase desde el indicador de nivel. Positivo: derecha; negativo: izquierda.",

    ["ui.text_33112b35"] = "Desplazamiento vertical del icono de clase desde el indicador de nivel. Positivo: arriba; negativo: abajo.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.arena.dark_background"] = "Activar fondo oscuro",

    ["ui.arena.protected_cast_texture"] = "Mostrar textura de lanzamiento ininterrumpible",

    ["ui.arena.protected_cast_icon_shield"] = "Mostrar escudo detrás del icono",

    ["ui.arena.protected_cast_silver_bar"] = "Colorear la barra de lanzamiento de plateado",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.arena.timers"] = "Temporizadores de arena",

    ["ui.arena.tremor_flash"] = "Mostrar un destello en cada pulso",
    ["ui.arena.timer_flash"] = "Mostrar un destello al terminar la cuenta atrás",
    ["ui.cc.invite_sound_cs2"] = "Sonido como en CS2",
    ["ui.cc.invite_sound_cs2_desc"] = "La DLL reproduce el sonido de CS2 cuando la ventana del juego parpadea en segundo plano. El sonido se detiene al volver al juego. Pulsa Probar y usa Alt+Tab en 3 segundos.",
    ["ui.arena.timer_tremor"] = "Pulsos de Tótem de Tremor",

    ["ui.arena.timer_mechanics"] = "Mecánicas de arena",
    ["ui.arena.timer_eyes"] = "Cristales de visión de las Sombras",

    ["ui.arena.timer_move"] = "Movimiento libre",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.arena.timer_icons"] = "Icono",

    ["ui.arena.timer_bars"] = "Barra",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.arena.timer_bar_height"] = "Altura de la barra",

    ["ui.arena.timer_bar_width"] = "Anchura de la barra",

    ["ui.arena.timer_bar_spacing"] = "Separación entre barras",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.tooltip.settings"] = "Ajustes de las descripciones",

    ["ui.tooltip.settings_desc"] = "Activa el modo de visualización seleccionado para las descripciones del juego.",

    ["ui.tooltip.mode"] = "Visualización",

    ["ui.tooltip.hidden"] = "No mostrar",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.nameplates.indicator_size"] = "Tamaño de los indicadores",

    ["ui.nameplates.change_scale"] = "Cambiar escala",

    ["ui.nameplates.hide_elite_dragon"] = "Ocultar dragón de élite",
    ["ui.disenchant.easy"] = "Desencantamiento fácil",
    ["ui.disenchant.help"] = "Mantén pulsada la tecla y haz clic izquierdo en un objeto resaltado de la bolsa para desencantarlo. Esto destruye el objeto. Requiere Encantamiento. No disponible en combate.",
    ["ui.nameplates.hide_level_skull"] = "Ocultar nivel",
    ["ui.nameplates.hide_level_background"] = "Ocultar fondo del nivel",

    ["ui.nameplates.friendly_class_name_colors"] = "Color de clase para nombres aliados",

    ["ui.nameplates.friendly_preview"] = "Aliado",

    ["ui.nameplates.level_background"] = "Fondo del nivel",

    ["ui.nameplates.friendly_names"] = "Nombres de aliados",

    ["ui.nameplates.friendly_class_names"] = "Nombres con color de clase",

    ["ui.nameplates.friendly_class_names_desc"] = "Colorea los nombres de jugadores amistosos según su clase. Con Awesome, la clase se obtiene directamente del indicador. El cliente estándar usa las listas actuales del grupo, banda, hermandad y campo de batalla, además del objetivo, foco y unidad bajo el ratón. Las clases obtenidas al pasar el ratón o seleccionar un objetivo se recuerdan hasta cambiar de zona. La caché no se guarda en disco.",

    ["ui.nameplates.mode_reload_hint"] = "|cFFFFD700Atención:|r Cambiar este ajuste requiere recargar la interfaz.",

    ["ui.text_b3e68b98"] = "Cantidad de objetos entre personajes",

    ["ui.text_0781c0a5"] = "Activar el seguimiento de cantidades",

    ["ui.options.saved"] = "Guardado",

    ["ui.options_09ba471fba"] = "Emociones",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.chat.emoji_button_alt"] = "Mostrar el botón de emojis solo al mantener {SUI_MODIFIER}",

    ["ui.chat.emoji_button_alt_desc"] = "Muestra el botón de emojis al mantener {SUI_MODIFIER}, independientemente del botón del menú del chat.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.chat.data_bar"] = "Barra de datos",

    ["ui.chat.data_bar.enabled"] = "Activar barra de datos",

    ["ui.chat.data_bar.alt_enabled"] = "Valor alternativo con {SUI_MODIFIER}",

    ["ui.chat.data_bar.alt_desc"] = "Muestra el valor alternativo mientras el modo {SUI_MODIFIER} está activo y restaura el principal al soltar la tecla. Los ajustes de texto y descripción se aplican a ambos valores de esta zona.",

    ["ui.chat.data_bar.alt_content"] = "Valor con {SUI_MODIFIER}",

    ["ui.chat.data_bar.alt_same"] = "Valor principal",

    ["ui.chat.data_bar.tooltip_appearance"] = "Apariencia de las descripciones",

    ["ui.chat.data_bar.tooltip_style"] = "Estilo de descripción",

    ["ui.chat.data_bar.tooltip_style_classic"] = "Aspecto predeterminado",

    ["ui.chat.data_bar.content"] = "Contenido",

    ["ui.chat.data_bar.text"] = "Mostrar texto",

    ["ui.chat.data_bar.text_desc"] = "Mostrar la etiqueta antes del valor. Al desactivarlo, el valor sigue visible.",

    ["ui.chat.data_bar.tooltip"] = "Mostrar descripción",

    ["ui.chat.data_bar.left"] = "Izquierda",

    ["ui.chat.data_bar.middle"] = "Centro",

    ["ui.chat.data_bar.right"] = "Derecha",

    ["ui.chat.always_show"] = "Mostrar siempre",
    ["ui.chat.always_class_color"] = "Mostrar siempre el color de clase",
    ["ui.chat.always_class_color_note"] = "Al activar esta opción, los nombres de los jugadores se muestran con el color de su clase en todas las pestañas y canales del chat. No puedes desactivarlo en una pestaña o canal concreto.",
    ["ui.chat.always_class_color_desc"] = "Activa el color de clase de los remitentes en todos los canales, incluidos los nuevos. Al desactivar esta opción, se desmarcan las casillas y puedes configurarlas manualmente.",
    ["ui.chat.in_chat"] = "En el chat",

    ["ui.chat.data_bar.desc"] = "Tres textos de información configurables debajo del chat.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.action_bars.micro_and_bags"] = "Micromenú y bolsas",

    ["ui.action_bars.page_numbers"] = "Números de página",

    ["ui.action_bars.position_scale"] = "Posición y escala",

    ["ui.action_bars.keyring"] = "Llavero",

    ["ui.action_bars.change_scale"] = "Cambiar escala",

    ["ui.action_bars.central_multilevel"] = "Central multinivel",

    ["ui.action_bars.buttons"] = "Botones",

    ["ui.action_bars.macro_names"] = "Nombres de macros",

    ["ui.action_bars.equipment_set_names"] = "Nombres de conjuntos",

    ["ui.action_bars.hide_equipment_set_names"] = "Ocultar nombres de conjuntos",

    ["ui.action_bars.equipment_set_sample"] = "Banda",

    ["ui.action_bars.move_stack"] = "Mover todo el grupo de paneles",

    ["ui.action_bars.detach"] = "Separar",

    ["ui.action_bars.attached_to"] = "unido a: %s",

    ["ui.action_bars.attached_here_one"] = "panel unido aquí: %s",

    ["ui.action_bars.attached_here_many"] = "paneles unidos aquí: %s",

    ["ui.action_bars.blizzard_interface"] = "Interfaz predeterminada de Blizzard",

    ["ui.action_bars.page_switching"] = "Cambio de página",

    ["ui.action_bars.frame_counter"] = "Contador de fotogramas",

    ["ui.action_bars.page_buttons"] = "Botones de cambio de página",

    ["ui.action_bars.micro_settings"] = "Ajustes de los botones del micromenú",

    ["ui.action_bars.bags_settings"] = "Ajustes de las bolsas",

    ["ui.action_bars.backpack_only"] = "Mostrar solo la mochila",

    ["ui.action_bars.backpack_scale_enabled"] = "Cambiar la escala de la mochila",

    ["ui.action_bars.backpack_only_desc"] = "Oculta los cuatro botones de bolsas y el llavero, dejando solo el botón de la mochila. Las bolsas siguen siendo accesibles.",

    ["ui.action_bars.change_position"] = "Cambiar posición",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.arena.reduce_spam"] = "Reducir avisos de arena",
    ["ui.cc.arena_countdown_offset"] = "Desfase de la cuenta atrás (s)",

    ["ui.cc.arena_countdown_offset_desc"] = "Desplaza el final entre −5 y +5 segundos. Un valor negativo termina antes; uno positivo, después. 0 no aplica corrección. Paso: 0.001 segundos (1 ms); puedes escribir el valor exacto en el campo.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.options_03ced8ccad"] = "Aspecto predeterminado",

    ["ui.options_0c9679e136"] = "Aspecto predeterminado",

    ["ui.options_197d675c99"] = "Aspecto predeterminado",

    ["ui.options_97669bb5d5"] = "Aspecto predeterminado",

    ["ui.options_cfdb8b654b"] = "Aspecto predeterminado",

    ["ui.options_b7a531d730"] = "Interfaz predeterminada de Blizzard (BFA)",



    ["ui.equipment.title"] = "Información del equipo",

    ["ui.unit_frames.pet_names"] = "Nombres de mascotas",

    ["ui.unit_frames.pet_names_desc"] = "Mostrar los nombres completos, acortar los nombres largos u ocultar los nombres en el marco de mascota.",

    ["ui.unit_frames.pet_names_full"] = "Nombres completos",

    ["ui.unit_frames.pet_names_hide"] = "Ocultar nombres",

    ["ui.equipment.score"] = "Mostrar GearScore / Item Level",

    ["ui.equipment.sources"] = "Mostrar fuentes del equipo",

    ["ui.equipment.sources_title"] = "Fuentes del equipo",

    ["ui.equipment.very_rare"] = "Objeto excepcionalmente raro",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.tooltip.control_title"] = "Control de descripciones",

    ["ui.tooltip.id_title"] = "ID en descripciones",

    ["ui.tooltip.show_ids"] = "Mostrar ID",

    ["ui.tooltip.position_title"] = "Cambiar posición de la descripción",

    ["ui.tooltip.position_desc"] = "Desplaza la descripción predeterminada desde la esquina inferior derecha. X/Y en cero mantiene la posición original. No mueve las descripciones del cursor ni las ancladas a objetos.",

    ["ui.tooltip.ownership_title"] = "Cantidades de objetos por personaje",

    ["ui.text_b7abef91"] = "Progreso del lanzamiento sobre el icono",

    ["ui.text_00375055"] = "Mostrar un indicador circular del progreso del lanzamiento sobre el icono del hechizo.",

    ["ui.text_ce053e70"] = "Mostrar el icono del hechizo actual a la izquierda de la barra de lanzamiento del jugador.",

    ["ui.castbar.player_icon_group"] = "Icono de hechizo del jugador",

    ["ui.castbar.latency_title"] = "Latencia de hechizos",

    ["ui.castbar.latency_enable"] = "Mostrar zona de latencia",

    ["ui.castbar.latency_desc"] = "La zona roja en la barra del jugador muestra el tiempo entre enviar un hechizo y recibir su inicio. En hechizos canalizados aparece a la izquierda. Su tamaño se limita a la barra.",

    ["ui.castbar.latency_text"] = "Mostrar latencia en milisegundos",

    ["ui.castbar.latency_text_position"] = "Posición del texto",

    ["ui.castbar.latency_above"] = "Encima de la barra",

    ["ui.castbar.latency_below"] = "Debajo de la barra",

    ["ui.castbar.latency_text_alpha"] = "Opacidad del texto",

    ["ui.nameplates.totems"] = "Tótems",

    ["ui.nameplates.pet.snakes"] = "Serpientes de la trampa",

    ["ui.nameplates.pet.mirrorimage"] = "Imágenes especulares",

    ["ui.nameplates.pet.waterelemental"] = "Elemental de agua",

    ["ui.nameplates.pet_display"] = "Visualización de mascotas y criaturas invocadas",

    ["ui.nameplates.pet_plates"] = "Mostrar indicadores de criaturas invocadas",

    ["ui.nameplates.pet_fallback_plates"] = "Mostrar indicador",

    ["ui.nameplates.pet_fallback_hide"] = "Ocultar por completo",

    ["ui.nameplates.pet_icon_castbars"] = "Mostrar barras de lanzamiento junto a los iconos",

    ["ui.nameplates.pet_plate_on_target"] = "Mostrar placa de nombre del objetivo actual",

    ["ui.nameplates.pet_icon_lifetime"] = "Mostrar tiempo de existencia en el icono",

    ["ui.nameplates.pet_icon_lifetime_desc"] = "Cuenta atrás circular para una criatura identificada tras observar una invocación de duración conocida. También usa datos disponibles del juego para tu mascota temporal. Sin datos de tiempo o vínculo con la criatura no se muestra un temporizador. Los números y su formato dependen de Tiempos de reutilización y temporizadores. Las duraciones pueden variar en servidores modificados.",

    ["ui.nameplates.pet.shadowfiend"] = "Maligno de las Sombras",

    ["ui.nameplates.pet.wolves"] = "Lobo espiritual",

    ["ui.nameplates.pet.gargoyle"] = "Gárgola",

    ["ui.nameplates.pet.ghoul"] = "Necrófago",

    ["ui.nameplates.pet.hunterpet"] = "Mascota de cazador",

    ["ui.nameplates.pet.imp"] = "Diablillo",

    ["ui.nameplates.pet.voidwalker"] = "Abisario",

    ["ui.nameplates.pet.felguard"] = "Guardia vil",

    ["ui.nameplates.pet.treants"] = "Antárboles (Fuerza de la Naturaleza)",

    ["ui.nameplates.pet.armyofthedead"] = "Ejército de muertos",

    ["ui.nameplates.pet.succubus"] = "Súcubo",

    ["ui.nameplates.pet.felhunter"] = "Manáfago",

    ["ui.nameplates.totem_display"] = "Visualización de tótems",

    ["ui.nameplates.totem_plates"] = "Mostrar indicadores de tótems",

    ["ui.nameplates.totem_icons"] = "Mostrar iconos en lugar de indicadores",

    ["ui.nameplates.tremor_animation"] = "Activar la animación de pulsos del Tótem de tremor",

    ["ui.nameplates.cleansing_animation"] = "Activar la animación de pulsos del Tótem de limpieza",

    ["ui.nameplates.change_icon_scale"] = "Cambiar escala del icono",

    ["ui.nameplates.icon_scale_offset"] = "Escala del icono",

    ["ui.nameplates.native_settings"] = "Indicadores de salud",

    ["ui.nameplates.allow_overlap"] = "Permitir superposición de indicadores",

    ["ui.nameplates.show_friends"] = "Indicadores de aliados",

    ["ui.nameplates.show_enemies"] = "Indicadores de enemigos",

    ["ui.nameplates.guardians"] = "Guardianes",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.cc.last_five_red"] = "Últimos |cffff0000segundos en rojo|r",
    ["ui.cc.red_threshold"] = "Mostrar en rojo a partir de (s)",

    ["ui.cc.compact_minutes"] = "Mostrar solo minutos (1–10 min)",

    ["ui.cc.compact_minutes_desc"] = "Mostrar minutos sin segundos, por ejemplo 3m en lugar de 3:05. Usa el mismo redondeo que los temporizadores de 10 minutos o más y conserva el tamaño del texto de 1–10 minutos.",

    ["ui.cc.show_tenths"] = "Mostrar décimas de segundo",

    ["ui.cc.tenths_threshold"] = "Mostrar décimas a partir de (s)",

    ["ui.cc.tenths_exceptions"] = "Excepciones",

    ["ui.cc.show_tenths_exceptions"] = "Mostrar excepciones",

    ["ui.cc.tenths_locations_help"] = "Marca las ubicaciones donde solo deben mostrarse segundos enteros.",

    ["ui.cc.location.actionBars"] = "Barras de acción",

    ["ui.cc.location.petBar"] = "Barra de mascota",

    ["ui.cc.location.forms"] = "Barra de actitudes y formas",

    ["ui.cc.location.spellbook"] = "Libro de hechizos",

    ["ui.cc.location.items"] = "Objetos en bolsas y equipo",

    ["ui.cc.location.playerAuras"] = "Auras del jugador",

    ["ui.cc.location.unitAuras"] = "Auras en marcos de unidad",

    ["ui.cc.location.groupAuras"] = "Auras de grupo y banda",

    ["ui.cc.location.auraTracking"] = "Seguimiento de auras",

    ["ui.cc.location.trackedCooldowns"] = "Seguimiento de reutilización",

    ["ui.cc.location.arena"] = "Temporizadores y abalorios de arena",

    ["ui.cc.location.diminishings"] = "Rendimiento decreciente",

    ["ui.cc.location.petLifetime"] = "Duración de criaturas invocadas",

    ["ui.cc.location.internalCooldowns"] = "Reutilizaciones internas",

    ["ui.cc.location.castbar"] = "Iconos de barras de lanzamiento",

    ["ui.cc.location.other"] = "Otros temporizadores circulares",

    ["ui.unit_frames.target_target"] = "Objetivo del objetivo",

    ["ui.unit_frames.focus_target"] = "Objetivo del foco",

    ["ui.unit_frames.relative_offset"] = "Desplazamiento desde la posición predeterminada junto al marco principal. Cero restaura la posición predeterminada.",

    ["ui.unit_frames.relative_drag"] = "Mover el marco con el ratón desde su posición predeterminada.",

    ["ui.unit_frames.reposition_desc"] = "Permitir mover los marcos del jugador, objetivo, foco, objetivo del objetivo y objetivo del foco.",

    ["ui.castbar.ignore_standard_offset"] = "Ignorar el desplazamiento predeterminado",

    ["ui.castbar.ignore_standard_offset_desc"] = "Con la posición activada y Y distinto de cero, no elevar la barra por la barra de mascota, barras adicionales u otros elementos de Blizzard. El desplazamiento parte de la posición base predeterminada.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.action_bars.show_panel_on_modifier_desc"] = "Mostrar el panel al instante mientras se mantiene {SUI_MODIFIER}. Al soltarlo, restaurar de inmediato su opacidad normal, salvo que el cursor esté sobre el panel. La duración de la animación solo se aplica al pasar el cursor.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.bindings.title"] = "Asignar teclas",

    ["ui.bindings.native_launcher"] = "Asignación fácil",

    ["ui.bindings.help"] = "Sitúa el cursor sobre un botón de barra y pulsa una tecla o botón del ratón.",

    ["ui.bindings.dialog_help"] = "Sitúa el cursor sobre un botón de barra y %spulsa una tecla|r o %sbotón del ratón|r.",

    ["ui.bindings.clear_help"] = "%s - borrar las asignaciones del botón seleccionado.",

    ["ui.bindings.character"] = "Solo para este personaje",

    ["ui.bindings.unbound"] = "Sin teclas asignadas",

    ["ui.bindings.hover_help"] = "Pulsa una tecla para asignarla. Escape borra las asignaciones.",

    ["ui.bindings.reassigned"] = "%s: se ha reemplazado la asignación de %s.",

    ["ui.bindings.failed"] = "No se pudo asignar la tecla. Se han restaurado las asignaciones anteriores.",

    ["ui.bindings.action_button"] = "Barra %d, botón %d",

    ["ui.created_bars.tab"] = "Crear",

    ["ui.created_bars.title"] = "Barras adicionales",

    ["ui.created_bars.new"] = "Crear barra",

    ["ui.created_bars.panel"] = "Barra %d",

    ["ui.created_bars.help"] = "Crea una barra y arrastra hechizos, objetos o macros. Funciona con todos los diseños. Acopla la barra encima o debajo de cualquier botón de otra barra.",

    ["ui.created_bars.slots"] = "Número de botones",

    ["ui.created_bars.docked"] = "Acoplada: el espacio y la escala siguen a la barra adyacente.",

    ["ui.created_bars.appearance_source"] = "La escala y el espacio entre botones se heredan de %s. La visibilidad se configura por separado para este panel.",

    ["ui.created_bars.undock"] = "Desacoplar barra",

    ["ui.created_bars.delete"] = "Eliminar barra",

    ["ui.created_bars.delete_confirm"] = "¿Eliminar esta barra y su contenido?",

})



-- Native settings/previews use T(), whose stable keys resolve through UIMaps.

SarychUI.RegisterUIMap("esES", {

    ["ui.options_759983dd1e"] = "Algunos ajustes rápidos pueden requerir recargar la interfaz. Los ajustes gráficos requieren reiniciar el juego por completo. |TInterface\\TutorialFrame\\UI-TutorialFrame-QuestCursor:36:36:0:0|t",

    ["ui.info_target.name"] = "Сарыч",

    ["ui.info_target.caption"] = "Сарыч - PNJ raro, ID 462. Páramos de Poniente.",

    ["ui.info_target.story"] = "Miles de jugadores han atravesado Páramos de Poniente sin sospechar siquiera de su existencia. Algunos lo encontraron por casualidad; otros nunca lo harán. Pero nada de eso cambia un hecho curioso:",

    ["ui.info_target.conclusion"] = "de todos los habitantes de Azeroth, Сарыч es el más cercano a las personas.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.unit_frames.thousands_suffix"] = "Sufijo de miles",
    ["ui.unit_frames.decimal_separator"] = "Separador decimal",
    ["ui.unit_frames.decimal_dot"] = "Punto (36.3)",
    ["ui.unit_frames.decimal_comma"] = "Coma (36,3)",
    ["ui.unit_frames.short_values"] = "Valores abreviados",
    ["ui.unit_frames.display_conditions"] = "Condiciones de visualización",

    ["ui.unit_frames.change_text_size"] = "Cambiar tamaño del texto",

    ["ui.unit_frames.disable_rest_state"] = "Desactivar indicador de descanso",

    ["ui.unit_frames.disable_leader_icon"] = "Desactivar icono de líder",

    ["ui.unit_frames.change_name_background"] = "Cambiar fondo del nombre",

    ["ui.unit_frames.change_pet_names"] = "Cambiar nombres de mascotas",

    ["ui.unit_frames.pvp"] = "JcJ",

})



-- Shared labels for unit frames, minimap, world map and action bars.

SarychUI.RegisterUIMap("esES", {

    ["ui.unit_frames.indicator_type"] = "Tipo de indicador",

    ["ui.unit_frames.blizzard_settings_note"] = "Ajustes estándar de la interfaz de Blizzard",

    ["ui.text_c7e65b14"] = "Ocultar indicador de dificultad de mazmorra/banda",

    ["ui.10_25_33cc4988"] = "Ocultar el indicador estándar del tamaño del grupo (10/25) y la dificultad normal o heroica.",

    ["ui.general_b250a3d6"] = "General",

    ["ui.text_0d7f9c9f"] = "Texturas",

    ["ui.text_3935620d"] = "Ocultar texturas sobre la barra de experiencia",

    ["ui.text_eb95753f"] = "Ocultar texturas sobre la barra de reputación",

    ["ui.text_87af228b"] = "Ocultar marcador de experiencia de descanso",

    ["ui.action_bars.side_panels"] = "Barras 3 y 4 (barras laterales)",

    ["ui.action_bars.change_y"] = "Cambiar posición Y",

    ["ui.action_bars.bag_contents"] = "Contenido de la barra",

    ["ui.action_bars.appearance_type"] = "Tipo de apariencia",

    ["ui.micro_menu_0fc8f435"] = "Micromenú",

    ["ui.options_8f8f9fd6cf"] = "Ocultar nombres de macros",

    ["ui.action_bars.scale_visibility"] = "Escala y visibilidad",

    ["ui.action_bars.rows"] = "Número de filas",

    ["ui.text_d6f132e5"] = "Dirección de crecimiento",

    ["ui.action_bars.grow_x"] = "Crecimiento horizontal",

    ["ui.action_bars.grow_y"] = "Crecimiento vertical",

    ["ui.action_bars.button_spacing"] = "Separación entre botones",

    ["ui.options_85d9486df1"] = "Derecha",

    ["ui.options_b52750122c"] = "Izquierda",

    ["ui.options_7e3eb48e2c"] = "Abajo",

    ["ui.options_7032fca89d"] = "Arriba",

    ["ui.map.allies"] = "Grupo y banda",

    ["ui.map.ally_style"] = "Apariencia de los aliados",

    ["ui.map.ally_blizzard"] = "Interfaz predeterminada de Blizzard",

    ["ui.map.ally_class"] = "Color de clase",

    ["ui.map.ally_combat_flash"] = "Indicación de combate",

    ["ui.map.ally_combat_flash_desc"] = "Las marcas de los aliados parpadean en rojo mientras están en combate. Al desactivarlo, los puntos mantienen el color de clase.",

    ["ui.action_bars.native_settings"] = "Barras de acción",

    ["ui.action_bars.bottom_left"] = "Barra inferior izquierda",

    ["ui.action_bars.bottom_right"] = "Barra inferior derecha",

    ["ui.action_bars.right"] = "Barra derecha",

    ["ui.action_bars.right_two"] = "Barra derecha 2",

    ["ui.action_bars.lock"] = "Bloquear barras de acción",

    ["ui.action_bars.always_show"] = "Mostrar siempre",

    ["ui.action_bars.secure_toggle"] = "Evitar desactivación accidental",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.attack.module"] = "Barras de hechizos y ataques",

    ["ui.attack.description"] = "Barras de lanzamiento, temporizadores de ataques y reutilización global.",

    ["ui.attack.swing"] = "Temporizador de ataques",

    ["ui.cc.gcd_timer"] = "Mostrar temporizador del GCD",
    ["ui.cc.gcd_edge"] = "Borde dorado del GCD",
    ["ui.cc.gcd_edge_desc"] = "Mostrar el borde radial dorado del GCD en las barras de acción, mascota y posturas.",
    ["ui.cc.aura_text_hint"] = "Si no ves los temporizadores en las auras del objetivo o del foco, reduce la escala mínima y el tamaño mínimo del icono en Condiciones de visualización.",
    ["ui.cc.gcd_bar_display"] = "Visualización de la barra",
    ["ui.attack.gcd"] = "Barra de reutilización global",

    ["ui.attack.gcd_style"] = "Barra de reutilización global sobre la barra del jugador. Siempre usa el estilo Dragonflight.",

    ["ui.attack.mainhand"] = "Mano principal",

    ["ui.attack.offhand"] = "Mano secundaria",

    ["ui.attack.ranged"] = "Ataque a distancia",

    ["ui.attack.twohand"] = "Arma de dos manos",

    ["ui.attack.hand_note"] = "La mano principal admite armas de una y dos manos. Las barras secundaria y a distancia requieren un arma adecuada.",

    ["ui.attack.height"] = "Altura",

    ["ui.attack.width"] = "Anchura",

    ["ui.attack.relative_width"] = "Anchura relativa a la barra de lanzamiento",

    ["ui.attack.opacity"] = "Opacidad",

    ["ui.attack.text"] = "Mostrar nombre y tiempo restante",

    ["ui.attack.move"] = "Mover libremente",

    ["ui.attack.reset_position"] = "Restablecer posición",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.attack.weapon_icon"] = "Mostrar icono del arma",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.options_ec1868c5a7"] = "Prueba",

    ["ui.test.start"] = "Iniciar prueba",

    ["ui.test.stop"] = "Detener prueba",

    ["ui.options_2aa205e3d3"] = "Prueba |cff00ff00(activa)|r",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.attack.style.bars"] = "Barras Dragonflight",

    ["ui.attack.style.timer"] = "Temporizador",

    ["ui.attack.style.icon"] = "Icono",
    ["ui.frame.combat_timer"] = "Mostrar temporizador",
    ["ui.frame.combat_inside"] = "Dentro del icono",
    ["ui.frame.pseudo_title"] = "Pseudocombate",
    ["ui.frame.pseudo_HUNTER"] = "Mascotas de %scazador%s",
    ["ui.frame.pseudo_WARLOCK"] = "Demonios de %sbrujo%s",
    ["ui.frame.pseudo_DEATHKNIGHT"] = "Necrófago de %scaballero de la Muerte%s",
    ["ui.frame.pseudo_MAGE"] = "Elemental de agua de %smago%s",
    ["ui.frame.pseudo_SHAMAN"] = "Lobos de %schamán%s",
    ["ui.frame.pseudo_casting"] = "Incluir lanzamientos de mascotas sin objetivo visible",
    ["ui.frame.pseudo_hint"] = "Solo en arenas. Si una mascota apunta a ti o a un aliado, Porrazo podría fallar contra su dueño aunque esté fuera de combate. Un icono semitransparente indica esa posibilidad.",
    ["ui.frame.combat_icon_settings"] = "Ajustes del icono",
    ["ui.frame.combat_timer_settings"] = "Ajustes del temporizador",
    ["ui.frame.combat_timer_hint"] = "Tiempo estimado para salir del combate. Las cifras parpadean durante los últimos 3 segundos. En el estilo Icono, el icono parpadea con ellas y sigue parpadeando después de llegar a cero. El estilo Blizzard conserva su propia animación.",

    ["ui.attack.icon_text_color"] = "Color del texto del icono",

    ["ui.attack.hide_icon_text"] = "Ocultar texto del icono",

    ["ui.attack.icon_and_text"] = "Icono y texto",

    ["ui.attack.icon_text_size"] = "Tamaño del texto del icono",

    ["ui.attack.icon_size"] = "Tamaño del icono",

    ["ui.attack.time_position"] = "Posición del tiempo",

    ["ui.attack.position.top"] = "Arriba",

    ["ui.attack.position.bottom"] = "Abajo",

    ["ui.attack.position.left"] = "Izquierda",

    ["ui.attack.position.right"] = "Derecha",

    ["ui.attack.show_name"] = "Mostrar nombre",

    ["ui.attack.show_time"] = "Mostrar tiempo",

    ["ui.attack.text_position"] = "Posición del texto",

    ["ui.attack.bar_to_move"] = "Barra que mover",

    ["ui.attack.position.inside_left"] = "Dentro, izquierda",

    ["ui.attack.position.inside_center"] = "Dentro, centro",

    ["ui.attack.position.inside_right"] = "Dentro, derecha",

    ["ui.attack.position.above_left"] = "Encima, izquierda",

    ["ui.attack.position.above_center"] = "Encima, centro",

    ["ui.attack.position.above_right"] = "Encima, derecha",

    ["ui.attack.position.below_left"] = "Debajo, izquierda",

    ["ui.attack.position.below_center"] = "Debajo, centro",

    ["ui.attack.position.below_right"] = "Debajo, derecha",

    ["ui.attack.position.outside_left"] = "Fuera, izquierda",

    ["ui.attack.position.outside_right"] = "Fuera, derecha",

    ["ui.floating_text.incoming"] = "Daño y sanación recibidos",

    ["ui.floating_text.healing"] = "Sanación recibida",

    ["ui.floating_text.damage"] = "Daño recibido",

    ["ui.floating_text.procs"] = "Texto de activaciones",



    ["ui.floating_text.extra_frame"] = "Marco adicional",

    ["ui.floating_text.alerts"] = "Avisos",



    ["ui.floating_text.other_messages"] = "Otros mensajes",



})



SarychUI.RegisterUIMap("esES", {

    ["ui.floating_text.combat_events"] = "Disipaciones y robo de hechizos",

    ["ui.floating_text.offensive"] = "Disipar y robar a enemigos",

    ["ui.floating_text.defensive"] = "Disipar a aliados",

    ["ui.floating_text.on_player"] = "Efectos eliminados de mí",

    ["ui.floating_text.sample_effect"] = "Palabra de poder: escudo",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.floating_text.failures"] = "Disipaciones fallidas",

    ["ui.floating_text.interrupts"] = "Interrupciones de hechizos",

    ["ui.floating_text.interrupted"] = "Interrumpido",

    ["ui.floating_text.sample_cast"] = "Bola de Fuego",

    ["ui.floating_text.result_failed"] = "Fallido",

    ["ui.floating_text.result_miss"] = "Fallo",

    ["ui.floating_text.result_resist"] = "Resistido",

    ["ui.floating_text.result_absorb"] = "Absorbido",

    ["ui.floating_text.result_immune"] = "Inmune",

    ["ui.floating_text.result_reflect"] = "Reflejado",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.group_castbar.free"] = "Posición libre de las barras de lanzamiento",

    ["ui.group_castbar.position"] = "Cambiar posición",

    ["ui.group_castbar.scale"] = "Escala de las barras de lanzamiento",

    ["ui.group_castbar.member"] = "Barra de lanzamiento del grupo",

})



SarychUI.RegisterUIMap("esES", {
    ["ui.group_frames.change_name_size"] = "Cambiar el tamaño del nombre",
    ["ui.group_frames.name_size"] = "Tamaño del nombre",
    ["ui.group_frames.change_indicator_size"] = "Cambiar el tamaño del texto de los indicadores",
    ["ui.group_frames.hide_pvp"] = "Ocultar el emblema JcJ",
    ["ui.group_frames.indicator_size"] = "Tamaño del texto de los indicadores",
})
SarychUI.RegisterUIMap("esES", { ["ui.group_frames.current_value"] = "Valor actual", ["ui.group_frames.change_spacing"] = "Cambiar la separación entre marcos", ["ui.group_frames.spacing"] = "Separación entre marcos" })



SarychUI.RegisterUIMap("esES", {

    ["ui.group_castbar.side"] = "Posición respecto al marco",

    ["ui.group_castbar.right"] = "Derecha",

    ["ui.group_castbar.left"] = "Izquierda",

    ["ui.group_castbar.top"] = "Arriba",

    ["ui.group_castbar.bottom"] = "Abajo",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.action_bars.text"] = "Texto",

    ["ui.action_bars.text_settings"] = "Ajustes del texto de teclas y macros",

    ["ui.action_bars.hotkey_text"] = "Teclas rápidas (atajos)",

    ["ui.action_bars.macro_text"] = "Nombres de macros",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.interface_style.dark"] = "Estilo oscuro",

    ["ui.interface_style.nameplate_border_color"] = "Color del borde de la placa de nombre",
    ["ui.interface_style.nameplate_aura_borders"] = "Bordes de las auras",

    ["ui.interface_style.world_font_restart"] = "El texto de la interfaz cambia al instante. Para cambiar o restaurar la fuente de los números de daño y los nombres sobre las unidades, cierra el juego por completo y vuelve a abrirlo. /reload no es suficiente.",

    ["ui.chat.data_bar.font"] = "Fuente del panel de información",

    ["ui.chat.change_font"] = "Cambiar fuente",

    ["ui.chat.change_buttons"] = "Cambiar botones",

    ["ui.chat.copy_shortcut_note"] = "Ctrl + clic izquierdo en la pestaña |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t",

    ["ui.chat.tabs_and_input"] = "Pestañas y entrada del chat",

    ["ui.chat.shorten_mode"] = "Modo de abreviación",
    ["ui.chat.shorten_auto"] = "Automático",
    ["ui.chat.square_brackets"] = "Activar corchetes",
    ["ui.chat.shorten_auto_help"] = "Muestra 4. Alex o [4] [Alex]. Hermandad y grupo usan [G] y [P]. Se conservan las abreviaturas manuales.",
    ["ui.chat.history_title"] = "Historial de mensajes",
    ["ui.chat.history_count"] = "Número de mensajes",
    ["ui.chat.history_help"] = "Puedes ampliar el límite predeterminado del historial de chat de 128 a 2500 mensajes.",
    ["ui.chat.ctrl_scroll_edge"] = "|cffffffffActivar |r|cFFFFD700Ctrl|r|cffffffff para ir rápidamente al inicio o al final del chat|r",
    ["ui.chat.scroll_shortcut_note"] = "al mantener Shift |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t",

    ["ui.interface_style.system_font"] = "Cambiar la fuente del sistema",

    ["ui.interface_style.bar_textures"] = "Cambiar las texturas de las barras",

    ["ui.interface_style.smooth"] = "Degradado suave",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.quick_settings.click_deselect"] = "Deseleccionar objetivo al hacer clic en un espacio vacío",

})



-- Complete settings labels; shared Russian sources also serve legacy callers.

SarychUI.RegisterUIMap("esES", {

    ["ui.1_e57d364e"] = "Muestra los botones del micromenú con opacidad completa al pasar el ratón.",

    ["ui.1_f239bfa5"] = "Muestra las bolsas con opacidad completa al pasar el ratón.",

    ["ui.1_fa8032e1"] = "Mostrar a la derecha 1",

    ["ui.2_bee6348d"] = "Mostrar a la derecha 2",

    ["ui.action_bars.bags"] = "Barra de bolsas",

    ["ui.action_bars.change_growth"] = "Cambiar dirección de crecimiento",

    ["ui.action_bars.change_rows"] = "Cambiar número de filas",

    ["ui.action_bars.change_spacing"] = "Cambiar espaciado",

    ["ui.action_bars.enable_panel"] = "Activar barra",

    ["ui.action_bars.free"] = "Barras libres",

    ["ui.action_bars.move_all"] = "Mover todo",

    ["ui.action_bars.move_all_desc"] = "Resalta todas las barras y selecciona una con el botón izquierdo. La ventana de coordenadas sigue la selección. Los centros y bordes se ajustan entre sí y al centro de la pantalla.",

    ["ui.action_bars.show_gryphons"] = "Mostrar grifos",
    ["ui.action_bars.left_gryphon"] = "Grifo izquierdo",
    ["ui.action_bars.right_gryphon"] = "Grifo derecho",
    ["ui.action_bars.move_all_title"] = "Mover todas las barras",

    ["ui.action_bars.page_eight_note"] = "Página de clase: Actitud defensiva, Árbol de vida o Danza de las Sombras.",

    ["ui.action_bars.page_nine_note"] = "Página de clase: Actitud rabiosa o Forma de oso.",

    ["ui.action_bars.page_seven_note"] = "Página de clase: Actitud de batalla, Forma felina o Sigilo.",

    ["ui.action_bars.page_ten_note"] = "Página de clase para Forma de lechúcico lunar.",

    ["ui.action_bars.page_two_note"] = "Segunda página de la barra principal, accesible al cambiar de página.",

    ["ui.action_bars.reset_free_confirm"] = "¿Restablecer todos los ajustes de barras libres? Se restablecerán la posición, apariencia y configuración de todas las barras.",

    ["ui.addon_management.title"] = "Gestión de addons",

    ["ui.adibags_44676b9c"] = "Apariencia predeterminada: tres grupos opcionales abajo; los objetos nuevos se resaltan con una animación verde.\nAdiBags: los objetos se ordenan en secciones predeterminadas y personalizadas; los nuevos aparecen primero en una sección Nuevos separada.",

    ["ui.arena.unit_number"] = "Arena %d",

    ["ui.arena1_5_090f985d"] = "En arenas, reemplaza el nombre sobre la placa enemiga por su número arena1–5.",

    ["ui.arena1_5_7d808d75"] = "Reemplaza los nombres enemigos por números arena1–5.",

    ["ui.aura_tracking.loss_of_control"] = "Pérdida de control",

    ["ui.aura_tracking.not_initialized"] = "El seguimiento de auras aún no se ha inicializado.",

    ["ui.bfa_343bc453"] = "Oculta las texturas superpuestas de reputación en los estilos Blizzard predeterminado y Blizzard (BFA). El relleno de reputación sigue visible.",

    ["ui.bfa_9429f5ac"] = "Oculta las cuatro texturas superpuestas de experiencia en los estilos Blizzard predeterminado y Blizzard (BFA). El relleno de experiencia sigue visible.",

    ["ui.blizzard_7ad4bb99"] = "Mejoras de la interfaz de Blizzard",

    ["ui.blizzard_bcc570e6"] = "Desplazamiento vertical de la barra de lanzamiento del jugador respecto a su posición de Blizzard.",

    ["ui.by_class"] = "Por clase",

    ["ui.configure"] = "Configurar",

    ["ui.configure_mode"] = "Modo de configuración",

    ["ui.cooldown_tracking.addon_style"] = "Estilo del addon",

    ["ui.cooldown_tracking.bar_appearance"] = "Apariencia de la barra",

    ["ui.cooldown_tracking.bar_color"] = "Color de barra",

    ["ui.cooldown_tracking.by_time"] = "Por tiempo restante",

    ["ui.cooldown_tracking.column_direction"] = "Dirección de columnas",
    ["ui.cooldown_tracking.column_spacing"] = "Espacio entre columnas",
    ["ui.cooldown_tracking.row_spacing"] = "Espacio entre filas",

    ["ui.cooldown_tracking.cooldown_order"] = "Orden de reutilizaciones",

    ["ui.cooldown_tracking.current_style"] = "Estilo de apariencia actual",

    ["ui.cooldown_tracking.enemy_names"] = "Nombres enemigos",

    ["ui.cooldown_tracking.expiring_bottom"] = "Próximos a terminar abajo",

    ["ui.cooldown_tracking.expiring_top"] = "Próximos a terminar arriba",

    ["ui.cooldown_tracking.from_center"] = "Desde el centro",

    ["ui.cooldown_tracking.grow_up"] = "Crecer hacia arriba",
    ["ui.cooldown_tracking.panel"] = "Panel que configurar",
    ["ui.cooldown_tracking.center_rows"] = "Centrar filas verticalmente",

    ["ui.cooldown_tracking.highlight_new"] = "Resaltar nuevas reutilizaciones",

    ["ui.cooldown_tracking.icon_growth"] = "Crecimiento de iconos",

    ["ui.cooldown_tracking.icon_position"] = "Posición del icono",

    ["ui.cooldown_tracking.icons_per_column"] = "Iconos por columna",

    ["ui.cooldown_tracking.icons_per_row"] = "Iconos por fila",

    ["ui.cooldown_tracking.interrupt_settings"] = "Ajustes de interrupciones",

    ["ui.cooldown_tracking.max_timers"] = "Máximo de temporizadores",

    ["ui.cooldown_tracking.on_arena_frames"] = "En marcos de arena",

    ["ui.cooldown_tracking.original_interruptbar"] = "InterruptBar original",

    ["ui.cooldown_tracking.plates"] = "En placas de nombre",
    ["ui.cooldown_tracking.plate_settings"] = "Ajustes de placas de nombre",
    ["ui.cooldown_tracking.aura_gap"] = "Separación de auras del jugador",
    ["ui.cooldown_tracking.audience"] = "Configurar hechizos para",
    ["ui.cooldown_tracking.allies"] = "Aliados",
    ["ui.cooldown_tracking.enemies"] = "Enemigos",
    ["ui.cooldown_tracking.placement"] = "Ubicación",

    ["ui.cooldown_tracking.separate_interrupts"] = "Visualización separada de interrupciones",

    ["ui.cooldown_tracking.show_for"] = "Mostrar para",

    ["ui.cooldown_tracking.standalone"] = "Separado en pantalla",

    ["ui.cooldown_tracking.style_settings"] = "Ajustes de %s",

    ["ui.dr_24b3c447"] = "Tiempo hasta el reinicio de DR",

    ["ui.dr_54e62d9a"] = "Ajustes de DR",

    ["ui.dr_713b70b0"] = "Pulsar antes del reinicio de DR",

    ["ui.dr_7b3e1403"] = "Muestra el marco de arrastre y la ventana de posición de los iconos de DR.",

    ["ui.dr_a32578d7"] = "Cuenta atrás de DR",

    ["ui.dragonflight_blizzard_335b5722"] = "Desplazamiento vertical de la barra Dragonflight del jugador respecto a su posición de Blizzard.",

    ["ui.exhaustiontick_dd2312e9"] = "Oculta el marcador de experiencia de descanso (ExhaustionTick) junto a la barra de experiencia, independientemente de sus texturas superpuestas.",


    ["ui.id_4a4df58f"] = "Añadir objeto (ID o enlace)",

    ["ui.internal_cooldowns.title"] = "Reutilizaciones internas de objetos",

    ["ui.itemid_5910af5f"] = "Introduce un ID, enlace o nombre de objeto. Se pueden trasladar objetos desde otra categoría personalizada.",

    ["ui.loot_history.button"] = "Activar el botón en la pestaña de botín",

    ["ui.loot_history.button_desc"] = "Añade un botón a la pestaña de botín para acceder rápidamente a LootHistory",

    ["ui.manual_filtering_adibags_3216f039"] = "Asigna objetos a secciones personalizadas manualmente, como el filtrado manual de AdiBags.",

    ["ui.mob_cc_cast_classic_elvui_aee59767"] = "Mueve las facultades del jugador a la derecha, sobre los iconos de otros efectos y movimiento. Los iconos cuadrados crecen hacia arriba en filas de dos.\n\nSi no hay iconos activos a la derecha, el bloque ocupa su lugar; cuando aparece uno, se desplaza encima.\n\nLos iconos centrales de control/silencio mantienen su posición normal, como si no hubiera facultades del jugador debajo.\n\nSe aplica al tipo de placa actual (Classic o ElvUI); cada perfil tiene su propio ajuste.",

    ["ui.mobility_other_elvui_ca36cecd"] = "Posición horizontal de los iconos derechos (movilidad/otros) respecto a la placa. En placas ElvUI sin barra de salud, el desplazamiento parte del borde derecho del nombre.",

    ["ui.move_named"] = "Mover libremente — %s",

    ["ui.options_00c4edc34f"] = "25% de duración",

    ["ui.options_032f264197"] = "Contraataque",

    ["ui.options_047fc6fcde"] = "Pícaro",

    ["ui.options_083baaa71e"] = "Abajo a la derecha",

    ["ui.options_08930838eb"] = "Salud",

    ["ui.options_09d695be7c"] = "Desplazamiento vertical",

    ["ui.options_0c0cd4d7e2"] = "Mascota ",

    ["ui.options_0caf7d4078"] = "Ajustes para el estilo: |cFFFFD700",

    ["ui.options_0d59ff51bc"] = "Ya existe una categoría con este nombre.",

    ["ui.options_0e569f0100"] = "Canal de anuncios en campos de batalla. Por defecto /decir, solo cerca.",

    ["ui.options_0f91bef92c"] = "/campo de batalla",

    ["ui.options_11688c1649"] = "Juntos",

    ["ui.options_118f9a2bd1"] = "Ajustes de anuncios",

    ["ui.options_11a7e20809"] = " h",

    ["ui.options_13105eecba"] = "|cffff6666Sin configurar|r  Daño de hechizos de mascota: %s -> Activado",

    ["ui.options_1371b3e2de"] = "para el segundo grupo de talentos",

    ["ui.options_1406ca4f01"] = "Anchura del marco de banda",

    ["ui.options_1411ab93fb"] = "Sin configurar",

    ["ui.options_1440a9e1cf"] = "Diagnóstico de errores",

    ["ui.options_14ec6fbaac"] = "Tecla de visibilidad de bolsas",

    ["ui.options_1730600b76"] = "Abajo a la izquierda",

    ["ui.options_1892ee22c9"] = "Tecla de visibilidad de marcos",

    ["ui.options_1add2bf047"] = "Desorientación",

    ["ui.options_1d33de17df"] = "Segunda",

    ["ui.options_1db4cbac2e"] = "Facultades de aliados",

    ["ui.options_1dc2e93777"] = "Pulsa una vez para ocultar los botones de bolsas y otra para mostrarlos.",

    ["ui.options_1e1b70b17c"] = "No se ha encontrado nada",

    ["ui.options_2049f0b17e"] = "Arriba a la izquierda",

    ["ui.options_2213ea6ce0"] = "Mostrar cuenta atrás circular",

    ["ui.options_239f0da0ee"] = "Sanación entrante",

    ["ui.options_282793904f"] = "Ciclón",

    ["ui.options_287d5be978"] = "Ocultar mensajes de la facción contraria",

    ["ui.options_2c489e3d4f"] = "Barra de posturas",

    ["ui.options_2c4bb65ef2"] = "Solo perjuicios disipables",

    ["ui.options_2d0d68b573"] = "en JcE",

    ["ui.options_2daa1dda18"] = "Miedo",

    ["ui.options_2ecf4bfaf0"] = "Historial de botín",

    ["ui.options_2ef8429521"] = "Mostrar bordes",

    ["ui.options_2f3034e4e5"] = "Por función",

    ["ui.options_2f5de61f6d"] = "Cualquiera",

    ["ui.options_359312f824"] = "Raro",

    ["ui.options_388892be39"] = "Columna",

    ["ui.options_3aece036e2"] = "Druida",

    ["ui.options_3b8980991e"] = "Tecla de visibilidad del micromenú",

    ["ui.options_3bcbea5a03"] = "en marcos de arena",

    ["ui.options_40f84160df"] = "%dm",

    ["ui.options_41cefae364"] = "0% — inmune",

    ["ui.options_41ef8737e1"] = "Caballero de la Muerte",

    ["ui.options_448cd691ec"] = "Objetos: %d",

    ["ui.options_464421ba3a"] = "Activar desplazamiento",
    ["ui.loot.offset_desc"] = "Desplaza los avisos de botín y sus vistas previas.",
    ["ui.loot.offset_y_desc"] = "Los valores positivos desplazan los avisos hacia arriba y los negativos hacia abajo.",
    ["ui.loot.castbar_offset_x_desc"] = "Los valores positivos desplazan los avisos a la derecha y los negativos a la izquierda.",

    ["ui.options_471f9e4430"] = "Mostrar mascotas",

    ["ui.options_486b12a88c"] = "Recarga la interfaz para aplicar la apariencia de arena.",

    ["ui.options_48b527cb15"] = "Por nombre",

    ["ui.options_4ae4c22b51"] = "Color del brillo según el nivel de DR",

    ["ui.options_4e8e254ff5"] = "Recarga pendiente:",

    ["ui.options_4ec12ac1a0"] = "Recarga pendiente",

    ["ui.options_5193a48961"] = "Pulsa una vez para ocultar el chat y otra para mostrarlo.",

    ["ui.options_530d64934f"] = "Solo en arenas",

    ["ui.options_55faef024c"] = "Fuera de un grupo",

    ["ui.options_577eff453b"] = "Muestra u oculta los elementos seleccionados de la barra de acción con una tecla asignada.",

    ["ui.options_5a4c6186b6"] = "Cambiar asignaciones de teclas",

    ["ui.options_5b9a431345"] = "No hay objetos de este tipo en las bolsas ni equipados",

    ["ui.options_5db35ebed5"] = "No hay suficientes espacios libres: se eliminarán las macros ausentes de la importación. Las idénticas conservarán sus espacios sin recrearse. Reemplazar macros generales afecta a todos los personajes de la cuenta.",

    ["ui.options_5e429287e7"] = "Poco común",

    ["ui.options_5ec7b0f52b"] = "Manualmente",

    ["ui.options_5ee724029c"] = "<Activación>",

    ["ui.options_6289321afb"] = "Visualización de salud",

    ["ui.options_6628847c23"] = "Reemplaza los nombres enemigos por números arena1–5 en placas y marcos de arena.",

    ["ui.options_68d6d535f1"] = "Crear preajuste...",

    ["ui.options_6bd1bdda6e"] = "Solo objetos no ligados",

    ["ui.options_6fbf89a550"] = "Mostrar tanque principal y ayudante principal",

    ["ui.options_715e8f0c32"] = "Renombrar",

    ["ui.options_71cf01a4a6"] = "Perjuicios",

    ["ui.options_71d19ee81f"] = "Mover libremente: grupo ",

    ["ui.options_71d6dac6f6"] = "Fila",

    ["ui.options_71e826e02f"] = "Ocultar mensajes de chat en el idioma de la facción contraria",

    ["ui.options_7319085668"] = "Tecla de visibilidad del minimapa",

    ["ui.options_768d3688c7"] = "¿Eliminar el preajuste seleccionado?",

    ["ui.options_77e6d89434"] = "Incapacitación",

    ["ui.options_78147b12c1"] = "Modo de prueba",

    ["ui.options_786596c841"] = "Canal al estar en un grupo, no en una banda, fuera de campos de batalla y arenas.",

    ["ui.options_79b2efce08"] = "Muestra u oculta la ventana de chat con una tecla asignada.",

    ["ui.options_79b471d2d2"] = "De derecha a izquierda",

    ["ui.options_7a30889e28"] = "|cffff6666Sin configurar|r  ",

    ["ui.options_7a917fc410"] = "Perdido",

    ["ui.options_7a95f3e4b5"] = "Icono del abalorio",

    ["ui.options_7ff17c0b3a"] = "Marco de arena",

    ["ui.options_81772be4d8"] = "<Bloqueo>",

    ["ui.options_821ea586ac"] = "Una categoría predeterminada ya usa este nombre.",

    ["ui.options_8696018d06"] = " d",

    ["ui.options_86bab9d866"] = " |cff00ff00(activado)|r",

    ["ui.options_8767894725"] = "Grupos juntos",

    ["ui.options_8811f150aa"] = "Abalorios del enemigo",

    ["ui.options_88c062bcae"] = "Introduce un nombre de categoría.",

    ["ui.options_8ba0377777"] = "Desencantar objetos ligados",

    ["ui.options_8c13c02ee0"] = "Indicador de amenaza",

    ["ui.options_8d81f9a069"] = "Predeterminado",

    ["ui.options_98d7deec1d"] = "Mostrar rendimientos decrecientes de prueba",

    ["ui.options_9a4b981d07"] = "Pulsa una vez para ocultar los elementos seleccionados y otra para mostrarlos.",

    ["ui.options_9b456fc919"] = "Cambiar macros",

    ["ui.options_9edd165db2"] = "Grupos horizontales",

    ["ui.options_9ef8b7f5c9"] = "Icono de activación",

    ["ui.options_a0ec787cf6"] = "Brujo",

    ["ui.options_a45f302f55"] = "Tecla de visibilidad del chat",

    ["ui.options_a652aa1e39"] = "Crea primero una categoría",

    ["ui.options_a715e4b300"] = "en JcJ",

    ["ui.options_a780bf0d28"] = "Horror",

    ["ui.options_a7c3a865fc"] = "Chamán",

    ["ui.options_a939f994e8"] = "50% de duración",

    ["ui.options_aa79e26801"] = "|cffccccccnameplate_range.dll:|r |cffffcc00Comprobando...|r",

    ["ui.options_aaa0ad4b38"] = "Aturdimiento desde sigilo",

    ["ui.options_ab787aae35"] = "Pulsa una vez para ocultar el minimapa y otra para mostrarlo.",

    ["ui.options_ae05bb46a5"] = "Indicadores de recursos",

    ["ui.options_aedaf0b5c6"] = "Por grupo",

    ["ui.options_b0b79f8658"] = "|cFFFFD700Nota:|r Asigna la misma tecla a todos los tipos de visibilidad para alternarlos juntos.",

    ["ui.options_b37b0742c3"] = "No se pudo añadir el objeto a la categoría.",

    ["ui.options_b5a569460b"] = "Porcentaje",

    ["ui.options_b5ed0fd19b"] = "Inmovilización aleatoria",

    ["ui.options_befe4d1d0d"] = "Desencantar objetos no ligados",

    ["ui.options_bf6379458c"] = "m",

    ["ui.options_c05431ad5a"] = "Mostrar u ocultar todos los ajustes rápidos",

    ["ui.options_c06133658c"] = "Introduce un ID, enlace o nombre de objeto válido.",

    ["ui.options_c3f46b6a25"] = "Avisos de botín",

    ["ui.options_c47561fc0e"] = "Por separado",

    ["ui.options_c4eda24a32"] = "Muestra u oculta los botones de bolsas con una tecla asignada.",

    ["ui.options_c54c1f3618"] = "Tecla de visibilidad de barras de acción",

    ["ui.options_c55f91575a"] = " jugadores",

    ["ui.options_c5768690ce"] = "Ajustes de facultades para el estilo: |cFFFFD700",

    ["ui.options_c690f9f1ef"] = "Cazador",

    ["ui.options_c90d5279c2"] = "Avisos de amigos",

    ["ui.options_c977ec91f0"] = "Pulsa una vez para ocultar los marcos seleccionados y otra para mostrarlos.",

    ["ui.options_cb7cb8d637"] = "Asignación de foco",

    ["ui.options_ce7c59f91a"] = "Sin contorno",

    ["ui.options_ce8bb52ac4"] = "Activar para esta calidad",

    ["ui.options_d04329afc1"] = "Anclaje",

    ["ui.options_d128a802a7"] = "Épico",

    ["ui.options_d479075562"] = "Muestra u oculta los marcos seleccionados con una tecla asignada.",

    ["ui.options_d4e6d35ce1"] = "Altura del marco de banda",

    ["ui.options_d5b8baf712"] = "Marcos de banda",

    ["ui.options_d5dfa1dd70"] = "Canal de anuncios en arena. Adaptativo de forma predeterminada.",

    ["ui.options_d7159dfedc"] = "A la izquierda, el objeto importado; a la derecha, su sustituto del mismo tipo entre el equipo y las bolsas.",

    ["ui.options_d90ac7733f"] = "Reemplazar objetos en macros /equip",

    ["ui.options_d93e04f383"] = "Control mental",

    ["ui.options_d94b5bdb98"] = "Arriba a la derecha",

    ["ui.options_db7a3d3a19"] = "No aplicar automáticamente",

    ["ui.options_dc3a407310"] = "Sin anclaje",

    ["ui.options_dd71c42ff5"] = "Canal fuera de grupos, bandas, arenas y campos de batalla.",

    ["ui.options_ddbc81acaf"] = "Paladín",

    ["ui.options_e3cfa5d003"] = "Mostrar rendimientos decrecientes de prueba |cff00ff00(activado)|r",

    ["ui.options_e4e2658c7c"] = "Sin hechizos",

    ["ui.options_e5d1d25361"] = "Muestra u oculta el micromenú con una tecla asignada.",

    ["ui.options_e62f0aa5ce"] = "Primera",

    ["ui.options_e683954705"] = "<Reprensión>",

    ["ui.options_e896dc91b2"] = "Muestra u oculta el minimapa con una tecla asignada.",

    ["ui.options_eb3a227136"] = "En todas partes",

    ["ui.options_eb72c9bc90"] = "Aviso de subida de nivel",

    ["ui.options_ec80e21f79"] = "Aturdimiento aleatorio",

    ["ui.options_f0b3349772"] = "en placas de nombre",

    ["ui.options_f0b5055d1a"] = "Seguimiento visual de activaciones (Cheese)",

    ["ui.options_f35b81bdbf"] = "Sin cambios.",

    ["ui.options_f613a40d8a"] = "Aturdimiento",

    ["ui.options_f6eaa84da9"] = "Este objeto ya está en la categoría seleccionada.",

    ["ui.options_f80a0cc7d0"] = "De izquierda a derecha",

    ["ui.options_f8c5b8ce30"] = "en un grupo de ",

    ["ui.options_f8eb0fd5b3"] = "Ordenar por:",

    ["ui.options_fa9cbea0d9"] = "Pulsa una vez para ocultar el micromenú y otra para mostrarlo.",

    ["ui.options_fb33e71885"] = "Canal al estar en una banda fuera de campos de batalla y arenas.",

    ["ui.options_fd56cc99ca"] = "No cambiar",

    ["ui.options_fdd56e3842"] = "Se desactivará el módulo de bolsas. Las bolsas predeterminadas de WoW volverán tras recargar.",

    ["ui.options_fdf0d000b0"] = "Activar pulsación",

    ["ui.options_ffed32b809"] = "Estilo seleccionado: |cFFFFD700",

    ["ui.options_ffff1c1b58"] = "para el primer grupo de talentos",

    ["ui.reload_aeb62c69"] = "Elige la disposición de las barras. Cambiar el tipo requiere /reload.",

    ["ui.sarychui_e897e7a7"] = "Modo de bolsas: predeterminadas o SarychUI",

    ["ui.settings_unavailable_combat"] = "Los ajustes no están disponibles en combate.",

    ["ui.spell_alerts.alpha"] = "Opacidad de alertas",

    ["ui.spell_alerts.show"] = "Mostrar alertas de hechizos",

    ["ui.talents.glyphs"] = "Glifos",

    ["ui.talents.keep_item_icons"] = "Mantener los iconos de objetos",

    ["ui.talents.replace_glyph_icons"] = "Reemplazar iconos de glifos",

    ["ui.talents.title"] = "Talentos",

    ["ui.text_00cfa448"] = "Dirección en la que se añaden nuevos perjuicios.",

    ["ui.text_00fc77cd"] = "Icono durante una activación",

    ["ui.text_063ea4a3"] = "Escala del bloque conjunto de beneficios y perjuicios.",

    ["ui.text_07cb6508"] = "Quitar",

    ["ui.text_08460f9f"] = "Restablecer posición",

    ["ui.text_0918b4ba"] = "Nombre",

    ["ui.text_09f49033"] = "Control de visibilidad",

    ["ui.text_11383b2e"] = "Escala del marco del jugador. La mascota sigue esta escala salvo que se active su escala independiente.",

    ["ui.text_117a6f88"] = "Categorías de control de masas",

    ["ui.text_121c72af"] = "Eliminar categoría",

    ["ui.text_124a0743"] = "Guardar los ajustes actuales como preajuste",

    ["ui.text_14132bdc"] = "Automático: tamaño máximo del grupo",

    ["ui.text_156d0d90"] = "Mostrar abalorios enemigos",

    ["ui.text_16bc7fbe"] = "Funciones de versiones más recientes",

    ["ui.text_17440b8e"] = "Activar configuración de teclas",

    ["ui.text_175f108b"] = "Colores del brillo",

    ["ui.text_185072e4"] = "Desplazamiento vertical del bloque de perjuicios.",

    ["ui.text_1adeab51"] = "Barra rápida",

    ["ui.text_1bd5830a"] = "Atenúa todo el marco de arena y sus indicadores fuera del alcance de una facultad de clase. La opacidad se comparte con los marcos de grupo. Si no se puede comprobar el alcance, el marco no cambia.",

    ["ui.text_1d8bb213"] = "Activar control de visibilidad",

    ["ui.text_1e01ce34"] = "Nueva categoría",

    ["ui.text_1e18147a"] = "Tiradas de botín",

    ["ui.text_2245ae1f"] = "Ocultar borde e icono de descanso",

    ["ui.text_227a2839"] = "Espaciado entre marcos",

    ["ui.text_24a8a936"] = "Beneficios",

    ["ui.text_2597b987"] = "Posición de la barra de lanzamiento",

    ["ui.text_265c5bf7"] = "Composición",

    ["ui.text_2d6755b7"] = "Reemplazar nombres por números",

    ["ui.text_2d9e9482"] = "Distancia desde el borde inferior de la pantalla a la ventana de chat.",

    ["ui.text_2efabbc4"] = "Desplazamiento horizontal del marco de mascota",

    ["ui.text_2f1167b2"] = "Icono de líder",

    ["ui.text_339d1836"] = "Reemplazar en marcos de arena",

    ["ui.text_357ccc3e"] = "Encima",

    ["ui.text_362b0189"] = "Categoría del objeto",

    ["ui.text_36552cd7"] = "Permite mover y escalar los beneficios y perjuicios del personaje.",

    ["ui.text_369f5bdc"] = "Viajes",

    ["ui.text_39fe3855"] = "Desplazamiento horizontal del bloque de beneficios.",

    ["ui.text_3b94034a"] = "Un único espaciado para botones y separaciones entre filas de barras.",

    ["ui.text_3c93accc"] = "Posición del jugador",

    ["ui.text_3d3de752"] = "Guarda el contenido de bolsas y banco y muestra qué personaje tiene un objeto. Funciona con ambos estilos de bolsas.",

    ["ui.text_3fda5970"] = "Desaturar durante la reutilización",

    ["ui.text_41b082f8"] = "Modo de macros",

    ["ui.text_43288cb5"] = "Desplazamiento horizontal del bloque de perjuicios.",

    ["ui.text_43d43b39"] = "Ajustes de color del sistema interno de capas de marcos.",

    ["ui.text_443c49da"] = "Debajo",

    ["ui.text_46295980"] = "Muestra iconos separados de facultades raciales. Sálvese quien pueda depende del ajuste de abalorios.",

    ["ui.text_463fa48e"] = "Inicio de pulsación, segundos",

    ["ui.text_46871c6e"] = "Coloca beneficios y perjuicios en un bloque o configúralos por separado.",

    ["ui.text_46d6ed48"] = "Ocultar icono de líder",

    ["ui.text_47703f98"] = "Objeto",

    ["ui.text_480389bb"] = "Categorías personalizadas",

    ["ui.text_4891095d"] = "¿Eliminar la categoría y todas sus asignaciones de objetos?",

    ["ui.text_4942ad78"] = "Perjuicios",

    ["ui.text_4a86d52f"] = "Abalorio",

    ["ui.text_4b15f9ab"] = "Marcos de grupo de estilo de banda",

    ["ui.text_51274595"] = "Anchura de barras",

    ["ui.text_539e8252"] = "Marcos",

    ["ui.text_5490b592"] = "Tamaño del grupo",

    ["ui.text_58faff2e"] = "Reglas de calidad",

    ["ui.text_59ed60d3"] = "Activar el borde también muestra la cuenta atrás circular.",

    ["ui.text_5c197234"] = "Distancia desde el borde izquierdo de la pantalla a la ventana de chat.",

    ["ui.text_5ce3cbc6"] = "Colores originales de perjuicios",

    ["ui.text_5d38ac98"] = "Automático: rama de talentos",

    ["ui.text_64c22039"] = "Reemplazar en placas de nombre",

    ["ui.text_68ffc289"] = "Dirección en la que se añaden nuevos beneficios.",

    ["ui.text_6b248c95"] = "Detectar especialización",

    ["ui.text_6b3ef2cc"] = "Envía un mensaje de chat solo cuando tu personaje interrumpe un lanzamiento con éxito.",

    ["ui.text_6b53aafe"] = "Acción",

    ["ui.text_6bb9579d"] = "Anuncio de interrupción",

    ["ui.text_6ec5daf7"] = "Escala del marco de foco.",

    ["ui.text_71cc30ee"] = "Mostrar a la izquierda",

    ["ui.text_728bf07d"] = "Espaciado entre iconos",

    ["ui.text_72c0780f"] = "Selección de apariencia",

    ["ui.text_73237e89"] = "Tamaño del texto de la barra de lanzamiento",

    ["ui.text_7634f307"] = "Eliminar preajuste seleccionado",

    ["ui.text_76f80fdd"] = "Oculta el borde de estado y el icono de descanso del marco del jugador. Los iconos de combate de la derecha no cambian.",

    ["ui.text_792dc3ff"] = "Actualizar preajuste seleccionado",

    ["ui.text_7991228e"] = "Desencantamiento inteligente",

    ["ui.text_79fa573d"] = "La activación se aplica inmediatamente. Recarga la interfaz para desactivar el módulo de forma segura.",

    ["ui.text_7bd23f05"] = "Visualización de la cuenta atrás",

    ["ui.text_7d7cdfe6"] = "Escala de beneficios y efectos temporales de armas.",

    ["ui.text_7f680edb"] = "Desplazamiento vertical del bloque de beneficios.",

    ["ui.text_82a8a795"] = "Permitir escalar el marco de mascota por separado",

    ["ui.text_854b2110"] = "Estilo de contorno",

    ["ui.text_8c4299ef"] = "Modo de asignación de teclas",

    ["ui.text_8cb12044"] = "Rendimientos decrecientes",

    ["ui.text_8d859025"] = "Opacidad fuera del alcance de la facultad",

    ["ui.text_8f1fd093"] = "Si las facultades caben en una fila, sus iconos tienen el tamaño del abalorio o racial. Varias filas usan los tamaños normales.",

    ["ui.text_8fa321b6"] = "Canal para mensajes de interrupción. Adaptativo: banda, grupo o /decir según la composición del grupo.",

    ["ui.text_93adcfb1"] = "Calidad de los objetos",

    ["ui.text_971aaa97"] = "Permite escalar los marcos de jugador, objetivo y foco. La mascota sigue la escala del jugador salvo que se active su escala independiente.",

    ["ui.text_977d7582"] = "Abrir ajustes de la barra de lanzamiento.",

    ["ui.text_97cd3359"] = "Canal según la ubicación:",

    ["ui.text_9970f435"] = "Muestra el marco de arrastre y la ventana de posición de la mascota.",

    ["ui.text_9a67d135"] = "Escala del marco del objetivo.",

    ["ui.text_a1b68a8d"] = "Introduce un nombre único para la sección personalizada.",

    ["ui.text_a45747bf"] = "Marcos de grupo",

    ["ui.text_a56dd277"] = "Muestra el marco para mover el bloque de auras conjunto.",

    ["ui.text_a5c82c15"] = "Pasar si la acción seleccionada no está disponible.",

    ["ui.text_a7a1a357"] = "Ubicación de la barra de lanzamiento",

    ["ui.text_a7f24ee5"] = "Desplazamiento vertical del bloque de auras conjunto respecto a la esquina superior derecha.",

    ["ui.text_a93804a3"] = "Distancia entre marcos de arena adyacentes (se guarda por separado para cada estilo).",

    ["ui.text_a997b839"] = "Desplazamiento horizontal del bloque de auras conjunto respecto a la esquina superior derecha.",

    ["ui.text_a9cd3794"] = "Canal",

    ["ui.text_afb43adf"] = "Estilo de interfaz",

    ["ui.text_afcbea71"] = "Muestra el marco para mover el bloque de beneficios.",

    ["ui.text_b03d525a"] = "Tamaño de la ventana de chat",

    ["ui.text_b0df4811"] = "Facultades del enemigo",

    ["ui.text_b101eb63"] = "Espaciado de barras",

    ["ui.text_b2f73031"] = "Tiradas de botín automáticas",

    ["ui.text_b5c7e6df"] = "Borde de la cuenta atrás circular",

    ["ui.text_b6c9ee32"] = "Los objetos de esta lista siempre van a la sección personalizada seleccionada. La sección Nuevos tiene mayor prioridad.",

    ["ui.text_b6ce1877"] = "Oculta coronas de líder e iconos de guía en los marcos de jugador, objetivo, foco y grupo.",

    ["ui.text_bc003cf9"] = "Posición de la ventana de chat",

    ["ui.text_be9ed157"] = "Mostrar especialización",

    ["ui.text_c08220b0"] = "Facultad racial",

    ["ui.text_c2a42dfa"] = "Nombre del nuevo preajuste",

    ["ui.text_ca53b40d"] = "Modo de descanso",

    ["ui.text_cb5f2672"] = "Iconos grandes en una sola fila",

    ["ui.text_d299e722"] = "Permitir mover el marco de mascota",

    ["ui.text_d6887791"] = "Espaciado entre botones y barras",

    ["ui.text_d76a10ce"] = "Color del texto",

    ["ui.text_d9c756b1"] = "Preajustes",

    ["ui.text_db155dc0"] = "Altura de la barra de lanzamiento",

    ["ui.text_de7831eb"] = "Escala del marco de mascota",

    ["ui.text_e159ce7c"] = "Activar automáticamente",

    ["ui.text_e1bbd340"] = "Dirección en la que se añaden nuevos beneficios y perjuicios.",

    ["ui.text_e22a12d7"] = "Desplazamiento vertical del marco de mascota",

    ["ui.text_e314385b"] = "Activar configuración de macros",

    ["ui.text_e8e60d86"] = "Grupo de talentos",

    ["ui.text_ed7b24eb"] = "Gestión del botín",

    ["ui.text_f3cc55ce"] = "Mostrar al pasar el ratón",

    ["ui.text_f5b5f122"] = "Muestra el marco para mover el bloque de perjuicios.",

    ["ui.text_f7255d5f"] = "Escala de los perjuicios del personaje.",

    ["ui.text_f7556aae"] = "Acciones de tirada de botín",

    ["ui.text_f8a147f1"] = "Ubicación de iconos",

    ["ui.text_f9374155"] = "Ubicación de abalorios",

    ["ui.text_faaa59ea"] = "Preajuste",

    ["ui.text_fbbfdb37"] = "Tamaño del texto",

    ["ui.text_fc7f8c42"] = "Reemplaza nombres por números en los marcos de arena predeterminados dentro de una arena.",

    ["ui.text_ffeaf14e"] = "Muestra iconos de abalorios. Para humanos, esta casilla muestra Sálvese quien pueda.",

    ["ui.texture"] = "Textura",

    ["ui.tinterface_pvpframe_pvp_arenapoints_icon_15_4_15_0a51d461"] = "|TInterface\\PVPFrame\\PVP-ArenaPoints-Icon:15.4:15.4:0:0|t Mostrar puntos de arena estimados",

    ["ui.tooltip.id_modifier_desc"] = "Mostrar ID solo al mantener {SUI_MODIFIER}",

    ["ui.wow_sarychui_reload_6d3b77c3"] = "Bolsas predeterminadas de WoW o bolsas SarychUI. Requiere /reload.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.action_bars.offset_note"] = "0 es la posición predeterminada de Blizzard. Los valores positivos elevan las barras y los negativos las bajan.",

    ["ui.bags.category_number"] = "Categoría %d",

    ["ui.unit_frames.pet_frame"] = "Marco de mascota",

    ["ui.nameplates.distance_purpose"] = "Muestra la distancia a la unidad en placas predeterminadas y ElvUI.\n\nRequiere nameplate_range.dll; sin ella no aparece el texto. El estado de la DLL está en Sistema.\n\nConfigura fuente, tamaño, contorno, sombra y desplazamiento en Módulos -> Indicadores de salud -> Distancia de placas.",

})

SarychUI.RegisterUIMap("esES", {

    ["ui.transfer_profiles.save"] = "Guardar personaje",

    ["ui.transfer_profiles.title"] = "Perfiles de barras guardados",

    ["ui.transfer_profiles.help"] = "Al guardar se actualiza la especialización activa de este personaje. Cambia de especialización y guarda de nuevo para añadir la otra. Los perfiles se comparten con todos los personajes de la cuenta.",

    ["ui.transfer_profiles.empty"] = "Aún no hay perfiles. Pulsa Guardar perfil arriba.",

    ["ui.transfer_profiles.saved"] = "Perfil %s guardado: especialización %d.",

    ["ui.transfer_profiles.spec"] = "Especialización %d",

    ["ui.transfer_profiles.what"] = "Qué aplicar",

    ["ui.transfer_profiles.macros"] = "Macros",

    ["ui.transfer_profiles.bindings"] = "Asignaciones de teclas",

    ["ui.transfer_profiles.actions"] = "Contenido de las barras",

    ["ui.transfer_profiles.apply"] = "Aplicar",

    ["ui.transfer_profiles.delete"] = "Eliminar",

    ["ui.transfer_profiles.delete_confirm"] = "¿Eliminar el perfil guardado %s y sus dos especializaciones?",

    ["ui.transfer_profiles.target"] = "Aplicar a la especialización actual %d. Los talentos no cambian.",

    ["ui.transfer_profiles.other_class"] = "No se pueden aplicar barras de acción ni talentos de otra clase.",

    ["ui.transfer_profiles.combat"] = "No se pueden guardar ni aplicar perfiles de barras en combate.",

    ["ui.transfer_profiles.vehicle"] = "Sal del vehículo o del modo de posesión antes de guardar un perfil.",

    ["ui.transfer_profiles.unavailable"] = "El almacenamiento de perfiles de barras no está disponible.",

    ["ui.transfer_profiles.missing_spec"] = "Esta especialización aún no se ha guardado.",

    ["ui.transfer_profiles.invalid"] = "No se puede leer el perfil: los datos están dañados o la versión no es compatible.",

    ["ui.transfer_profiles.spec_changed"] = "La especialización activa ha cambiado. Abre de nuevo el perfil guardado.",

    ["ui.transfer_profiles.select_category"] = "Selecciona qué aplicar.",

    ["ui.transfer_profiles.macros_help"] = "Restaura macros de cuenta y de personaje. Si no hay espacio, se pedirá confirmar la sustitución.",

    ["ui.transfer_profiles.bindings_help"] = "Sustituye las asignaciones de teclas de este personaje por las guardadas.",

    ["ui.transfer_profiles.actions_help"] = "Restaura hechizos, objetos y macros en las 120 casillas nativas de la especialización actual. Los hechizos desconocidos se omiten y sus casillas se vacían. Las macros necesarias se crean o actualizan aunque Macros esté desmarcado. La apariencia y la posición no cambian.",

})

SarychUI.RegisterUIMap("esES", {

    ["ui.transfer_profiles.talents"] = "Talentos",

    ["ui.transfer_profiles.talents_unavailable"] = "El módulo de talentos aún no está listo.",

    ["ui.transfer_profiles.talents_missing"] = "Este guardado no contiene talentos. Guarda el personaje de nuevo.",

    ["ui.transfer_profiles.talents_busy"] = "Espera a que termine la aplicación de talentos.",

    ["ui.transfer_profiles.talents_reset"] = "Restablece tus talentos con un instructor antes de aplicar esta configuración. Los demás ajustes no se han aplicado.",

    ["ui.transfer_profiles.talents_points"] = "No hay suficientes puntos de talento disponibles. Los demás ajustes no se han aplicado.",

    ["ui.transfer_profiles.talents_failed"] = "No se pudo confirmar la aplicación de talentos. Comprueba tu configuración e inténtalo de nuevo.",

})





SarychUI.RegisterUIMap("esES", {

    ["ui.options_11f75c40e1"] = "|cffff8800Aviso:|r puede añadir mensajes de diagnóstico al chat.",

    ["ui.options_4e476f60d3"] = "|cFFFFD700Nota:|r actívalo a petición de Sarych para investigar errores y mejorar el addon.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.nameplate_api.integration"] = "API de placas",

    ["ui.nameplate_api.description"] = "Usa Sarych API o AwesomeWotlk cuando esté disponible para unidades y auras. Sin ellos se mantiene la compatibilidad con el cliente estándar.",

    ["ui.nameplate_api.range_set"] = "API de placas activada; nameplateDistance establecido en 42.",

    ["ui.nameplate_api.range_unavailable"] = "API de placas activada. El CVar opcional nameplateDistance no está disponible.",

    ["ui.nameplate_api.not_detected"] = "|cffff4444No se detectó Sarych API ni AwesomeWotlk disponible.|r",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.nameplate_api.connected"] = "|cff00ff00Conectado: %s|r",

    ["ui.nameplate_api.available_disabled"] = "|cffffcc00Disponible: %s. Integración desactivada.|r",

    ["ui.nameplate_api.control_hint"] = "En Warcraft Lab Control: activa Awesome. Los demás módulos se pueden seleccionar por separado; después reinicia el juego.",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.system.extended.title"] = "Modo ampliado",

    ["ui.system.extended.active"] = "El modo ampliado está activo",

    ["ui.system.extended.standard"] = "El modo estándar está activo",

    ["ui.system.extended.active_help"] = "Se utilizan funciones adicionales del cliente del juego.",

    ["ui.system.extended.available_help"] = "Modificación del cliente detectada. El modo ampliado está disponible para activarse.",

    ["ui.system.extended.unavailable_help"] = "El modo ampliado requiere una modificación adicional del cliente.",

    ["ui.system.extended.reload"] = "Cambiar este ajuste requiere recargar la interfaz.",

    ["ui.system.extended.description"] = "Modo ampliado: funciones adicionales del cliente, Sarych API, AwesomeWotlk, API de placas.",

})



SarychUI.RegisterUIMap("esES", { ["ui.system.extended.performance"] = "Máximo rendimiento" })





SarychUI.RegisterUIMap("esES", { ["ui.common.go_to"] = "Ir" })





SarychUI.RegisterUIMap("esES", { ["ui.system.extended.required_for"] = "El modo ampliado debe estar activado para «%s»." })



SarychUI.RegisterUIMap("esES", { ["ui.nameplates.flexible.title"] = "Ajustes avanzados" })



SarychUI.RegisterUIMap("esES", { ["ui.common.reset"] = "Restablecer" })

SarychUI.RegisterUIMap("esES", { ["ui.arena.choose_style"] = "Elige el estilo de los marcos de arena" })
SarychUI.RegisterUIMap("esES", { ["ui.arena.extra_title"] = "Funciones adicionales de arena" })
SarychUI.RegisterUIMap("esES", { ["ui.arena.general"] = "Generales" })
SarychUI.RegisterUIMap("esES", { ["ui.arena.fill_settings"] = "Ajustes del relleno" })
SarychUI.RegisterUIMap("esES", { ["ui.arena.move"] = "Mover" })
SarychUI.RegisterUIMap("esES", { ["ui.arena.reset_all_confirm"] = "¿Restablecer el estilo %s, la posición de los marcos y los ajustes comunes de arena, incluidos los temporizadores y abalorios? Se conservarán los ajustes del otro estilo." })
SarychUI.RegisterUIMap("esES", { ["ui.nameplates.flexible.reset_confirm"] = "¿Restablecer los ajustes de «%s» a sus valores predeterminados?" })



SarychUI.RegisterUIMap("esES", { ["ui.nameplates.flexible.deep_settings"] = "Ajustes detallados" })





SarychUI.RegisterUIMap("esES", {

    ["ui.floating_text.native.general"] = "Principal",

    ["ui.floating_text.native.title"] = "Texto de combate",

    ["ui.floating_text.native.target_damage"] = "Daño al objetivo",

    ["ui.floating_text.native.target_effects"] = "Efectos del objetivo",

    ["ui.floating_text.native.periodic_damage"] = "Daño periódico",

    ["ui.floating_text.native.other_effects"] = "Mostrar para objetivos de otros jugadores",

    ["ui.floating_text.native.pet_damage"] = "Daño de mascota",

    ["ui.floating_text.native.healing"] = "Sanación",

    ["ui.floating_text.native.enabled"] = "Mostrar mi texto de combate flotante",

    ["ui.floating_text.native.misses"] = "Esquivas, paradas y fallos",

    ["ui.floating_text.native.low_resources"] = "Salud y maná bajos",

    ["ui.floating_text.native.reduction"] = "Reducción de daño",

    ["ui.floating_text.native.energy"] = "Ganancia de energía",

    ["ui.floating_text.native.reputation"] = "Cambios de reputación",

    ["ui.floating_text.native.periodic_energy"] = "Ganancia periódica de energía",

    ["ui.floating_text.native.reactives"] = "Facultades reactivas",

    ["ui.floating_text.native.honor"] = "Honor",

    ["ui.floating_text.native.healers"] = "Sanadores amistosos",

    ["ui.floating_text.native.auras"] = "Auras",

    ["ui.floating_text.native.combat_state"] = "Estado de combate",

    ["ui.floating_text.native.combo"] = "Puntos de combo",

    ["ui.floating_text.native.mode"] = "Modo",

    ["ui.floating_text.native.up"] = "Desplazar hacia arriba",

    ["ui.floating_text.native.down"] = "Desplazar hacia abajo",

    ["ui.floating_text.native.arc"] = "Arco",

})



SarychUI.RegisterUIMap("esES", { ["ui.arena.tab_binding_description"] = "Tab selecciona al jugador enemigo más cercano, sin incluir mascotas." })





SarychUI.RegisterUIMap("esES", {

    ["ui.floating_text.style.title"] = "Estilo del texto",

    ["ui.floating_text.style.design"] = "Estilo de los números",

    ["ui.floating_text.style.plane"] = "Orden de dibujo",

    ["ui.floating_text.style.stroke"] = "Estilo del contorno",

    ["ui.floating_text.style.classic"] = "Clásico",

    ["ui.floating_text.style.midnight"] = "Midnight",

    ["ui.floating_text.style.legion"] = "Legion",

    ["ui.floating_text.style.under"] = "Debajo de las placas",

    ["ui.floating_text.style.above"] = "Encima de las placas",

    ["ui.floating_text.style.feel"] = "Movimiento y tamaño",

    ["ui.floating_text.style.size"] = "Tamaño, %",

    ["ui.floating_text.style.speed"] = "Velocidad, %",

    ["ui.floating_text.style.spread"] = "Dispersión, %",

    ["ui.floating_text.style.gravity"] = "Gravedad, %",

    ["ui.floating_text.style.crit"] = "Aumento de golpes críticos, %",

    ["ui.floating_text.style.rainbow"] = "Velocidad del arcoíris, /s",

    ["ui.floating_text.style.reset_confirm"] = "¿Restablecer los ajustes del estilo del texto?",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.floating_text.style.color"] = "Color",

    ["ui.floating_text.style.prism"] = "Color arcoíris",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.floating_text.style.deep_settings"] = "Ajustes avanzados",

    ["ui.floating_text.style.grouping"] = "Separador de cifras",

    ["ui.floating_text.style.comma"] = "Coma (1,234,567)",

    ["ui.floating_text.style.dot"] = "Punto (1.234.567)",

})



SarychUI.RegisterUIMap("esES", {

    ["ui.unit_outlines.title"] = "Contornos de unidades",

    ["ui.unit_outlines.who"] = "Mostrar en",

    ["ui.unit_outlines.target"] = "Objetivo",

    ["ui.unit_outlines.self"] = "Tu personaje",

    ["ui.unit_outlines.hostile"] = "Jugadores enemigos",

    ["ui.unit_outlines.friendly"] = "Jugadores amistosos",

    ["ui.unit_outlines.width"] = "Grosor, px",

    ["ui.unit_outlines.scale"] = "Escalar con la resolución",

    ["ui.unit_outlines.strength"] = "Intensidad, %",

    ["ui.unit_outlines.side"] = "Lado del contorno",

    ["ui.unit_outlines.outside"] = "Exterior",

    ["ui.unit_outlines.inside"] = "Interior",

    ["ui.unit_outlines.both"] = "Ambos lados",

    ["ui.unit_outlines.reset_confirm"] = "¿Restablecer los ajustes de contornos de unidades?",

    ["ui.bags.split_space"] = "Necesitas una casilla libre en una bolsa compatible para dividir la pila antes de comerciar.",

    ["ui.bags.split_wait"] = "Espera a que termine la división de la pila.",

    ["ui.bags.split_incomplete"] = "No se pudo devolver la pila dividida al cursor. Revisa los objetos de tus bolsas.",

    ["ui.aura_tracking.compact_single"] = "Mantener compacto un único efecto",

    ["ui.arena.hide_team_counts"] = "Ocultar el número de jugadores por equipo",

    ["ui.arena.team_counts_on_change"] = "Mostrar brevemente el contador al cambiar el número de jugadores",
    ["ui.arena.hide_team_counts_note"] = "Oculta los contadores de ambos equipos en la parte superior de la pantalla.",

    ["ui.party_abilities.trinkets_inside_frame"] = "Mostrar abalorios dentro del marco",

})



SarychUI.RegisterUIMap("esES", {
    ["ui.unit_frames.vehicle.pet_note"] = "En el modo de vehículos de Blizzard, el marco pequeño usa su posición y escala originales respecto al jugador. Tus ajustes se conservan.",
    ["ui.unit_frames.vehicle.status"] = "Marco del jugador y vehículos",
})


SarychUI.RegisterUIMap("esES", {
    ["ui.unit_frames.vehicle.anchor_conflict"] = "Conflicto de anclaje de PlayerFrame: desactiva el movimiento del marco en otro addon y recarga la interfaz.",
    ["ui.unit_frames.vehicle.frames_pending"] = "Esperando a que se carguen los marcos de Blizzard.",
    ["ui.unit_frames.vehicle.combat_pending"] = "El cambio de posición espera a que termine el combate.",
    ["ui.loot.quick_disenchant"] = "Desencantamiento rápido",
    ["ui.loot.quick_disenchant_desc"] = "Mantén pulsada la tecla seleccionada y haz clic en Desencantar en una tirada de botín para omitir la confirmación.",
    ["ui.unit_frames.vehicle.invalid_request"] = "Solicitud de posición rechazada: comprueba las coordenadas.",
})
