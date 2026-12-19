do

-- SarychUI Russian Localization (ruRU)



local L = {
	["ui.personal_resources.auras_alignment"] = "Выравнивание аур",
	["ui.personal_resources.auras_flash"] = "Мигание как у Blizzard",
	["ui.personal_resources.auras_flash_desc"] = "Плавно менять прозрачность аур в последние 31 секунду, как у стандартных баффов Blizzard. Работает независимо от кругового CD и текста.",
	["ui.personal_resources.auras_desc"] = "Показывать положительные эффекты на вашем персонаже, наложенные им самим. Учитывается полная длительность эффекта, а не оставшееся время. Постоянные и чужие эффекты исключены. Текст использует расширение «Перезарядки и таймеры».",
	["ui.personal_resources.auras_title"] = "Ауры персонажа",
	["ui.personal_resources.auras_duration"] = "Длительность меньше (сек.)",
	["ui.personal_resources.auras_cooldown"] = "Круговое CD",
	["ui.personal_resources.auras_text"] = "Текст таймера",}
L["ui.plates_auras.only_my_auras"] = "Показывать только мои ауры"
L["ui.plates_auras.only_my_auras_desc"] = "Во всех группах показывать только ауры, наложенные вашим персонажем. Имеет приоритет над разрешениями для чужих аур и настройкой «Снять ограничения»."
L["ui.plates_auras.unregistered_debuffs"] = "Показывать все незарегистрированные дебафы"
L["ui.plates_auras.unregistered_debuffs_desc"] = "Показывать незарегистрированные дебафы вашего персонажа. Чтобы видеть и чужие дебафы, включите «Снять ограничения»."
L["ui.plates_auras.unregistered_others"] = "Снять ограничения"
L["ui.plates_auras.unregistered_others_desc"] = "Показывать незарегистрированные дебафы от любых источников, включая других игроков. Зарегистрированные заклинания сохраняют свои настройки."
L["ui.nameplates.legion_auto_name"] = "Размер имени как в Legion"
L["ui.nameplates.gcd_show_pets"] = "Показывать у питомцев"
L["ui.nameplates.gcd_anchor_name"] = "Крепить к имени"
L["ui.nameplates.gcd_name_side"] = "Сторона крепления"
L["ui.nameplates.gcd_name_left"] = "Слева (учитывая дистанцию)"
L["ui.nameplates.gcd_name_right"] = "Справа от имени"
L["ui.nameplates.legion_width"] = "Ширина полос"
L["ui.nameplates.legion_health_height"] = "Высота здоровья"
L["ui.nameplates.legion_cast_height"] = "Высота полосы заклинаний"
L["ui.nameplates.legion_name_size"] = "Размер имени"
L["ui.nameplates.legion_class_health"] = "Здоровье в цвет класса"
L["ui.nameplates.legion_show_cast"] = "Полоса заклинаний"
L["ui.nameplates.legion_name_alignment"] = "Крепление имени"
L["ui.nameplates.legion_name_left"] = "Слева"
L["ui.nameplates.legion_name_center"] = "По центру"
L["ui.nameplates.legion_name_right"] = "Справа"
L["ui.nameplates.legion_limit_name"] = "Ограничивать ширину имени"
L["ui.nameplates.legion_expand_target_name"] = "Раскрывать имя при выборе цели"
L["ui.nameplates.legion_preview_cast"] = "Огненный шар"
L["ui.nameplates.legion_reset"] = "Сбросить оформление Legion"
L["ui.player_resources.bar_texture"] = "Текстура"
L["ui.player_resources.border_intensity"] = "Интенсивность обводки"
L["ui.player_resources.texture_default"] = "По умолчанию"
L["ui.player_resources.texture_legion"] = "Легион"
L["ui.infinite_ignore.statistics_total"] = "Всего в списке: %d"
L["ui.infinite_ignore.statistics_server"] = "На сервере: %d"
L["ui.infinite_ignore.statistics_local"] = "Только локально: %d"
L["ui.infinite_ignore.title"] = "Бесконечное игнорирование"
L["ui.infinite_ignore.purpose"] = "Дополнительный список игнора без ограничения количества записей."
L["ui.infinite_ignore.enable_desc"] = "Использовать дополнительный игнор. При выключении действует только серверный список; сохранённые записи остаются до очистки."
L["ui.infinite_ignore.clear"] = "Очистить список"
L["ui.infinite_ignore.clear_desc"] = "Удалить сохранённый список этого сервера и фракции, а также серверный игнор текущего персонажа."
L["ui.infinite_ignore.clear_confirm"] = "Удалить весь дополнительный список этого сервера и фракции и серверный игнор текущего персонажа? Это действие нельзя отменить."
L["ui.infinite_ignore.statistics"] = "Всего в списке: %d\nНа сервере: %d · Только локально: %d"
L["ui.infinite_ignore.storage"] = "Список общий для ваших персонажей одного сервера и фракции. Новые записи сохраняются локально. При выключении расширения они сохраняются, но не действуют."
L["ui.infinite_ignore.conflict"] = "Отключите отдельный аддон IgnoreMore и выполните /reload, чтобы использовать это расширение."
L["ui.infinite_ignore.invalid"] = "Укажите имя игрока для игнора."
L["ui.infinite_ignore.self"] = "Вы не можете игнорировать себя."
L["ui.infinite_ignore.already"] = "%s уже находится в списке игнора."
L["ui.infinite_ignore.added"] = "%s добавлен в дополнительный список игнора."
L["ui.infinite_ignore.removed"] = "%s удалён из списка игнора."
L["ui.infinite_ignore.missing"] = "Этот игрок не найден в списке игнора."
L["ui.personal_resources.totems_title"] = "Тотемы шамана"
L["ui.cc.location.nameplateAuras"] = "Ауры на индикаторах здоровья"
L["ui.cc.last_five_red"] = "Последние |cffff0000секунды красными|r"
L["ui.cc.red_threshold"] = "Окрашивать красным начиная с (сек.)"
L["ui.cc.nameplate_auras_exempt"] = "Исключение для модуля «Ауры на индикаторах здоровья»"
L["ui.cc.aura_tracking_exempt"] = "Исключение для расширения «Отслеживание аур»"
L["ui.cc.nameplate_auras_exempt_desc"] = "Показывать таймеры аур на индикаторах здоровья без учёта минимального размера и масштаба иконок."
L["ui.cc.aura_tracking_exempt_desc"] = "Показывать таймеры отслеживаемых аур без учёта минимального размера и масштаба иконок."
L["ui.cc.personal_resources_exempt"] = "Исключение для расширения «Персональный индикатор ресурсов»"
L["ui.cc.personal_resources_exempt_desc"] = "Показывать числа на персональных ресурсах без учёта минимального масштаба и размера иконок."
L["ui.cc.location.personalResources"] = "Персональный индикатор ресурсов"

L["ui.personal_resources.runes_title"] = "Руны рыцаря смерти"
L["ui.personal_resources.combo_title"] = "Серия приёмов"
L["ui.personal_resources.combo_anchor"] = "Крепление"
L["ui.personal_resources.combo_y"] = "Смещение по Y"
L["ui.personal_resources.combo_spacing"] = "Отступ между иконками"
L["ui.personal_resources.combo_points"] = "Показывать комбо-очки"

L["ui.profiles.recommended"] = "Рекомендуемый профиль Сарыча"

L["ui.profiles.clean_slate"] = "С чистого листа"

L["ui.profiles.export"] = "Экспорт профиля"

L["ui.profiles.import"] = "Импорт профиля"

L["ui.profiles.import_help"] = "Вставьте строку. Профиль будет добавлен в список для применения."

L["ui.profiles.imported"] = "Добавлен профиль «%s». Выберите его в списке и нажмите «Применить»."

L["ui.profiles.invalid"] = "Не удалось прочитать профиль. Проверьте строку импорта."

L["ui.profiles.version"] = "Версия профиля не поддерживается. Используйте совместимую версию SarychUI."

L["ui.profiles.working"] = "Подготовка профиля…"

L["ui.profiles.busy"] = "Дождитесь завершения текущего переноса профиля."

L["ui.profiles.too_large"] = "Профиль превышает допустимый размер переноса."

L["ui.class_color_for_health_bar_820c8c62"] = "Цвет класса для полосы здоровья"

L["ui.ufl.name"] = "UnitFrameLayers"
L["ui.ufl.desc"] = "Показывает входящее лечение и сколько урона могут поглотить щиты. Анимирует потерю здоровья."

L["ui.unit_frames.resource_effects"] = "Текстуры на полосе ресурса игрока"

L["ui.unit_frames.player_class_color"] = "Player игрока: цвет класса"

L["ui.announcements.party_abilities"] = "Объявлять способности союзников"

L["ui.announcements.party_abilities_desc"] = "При |cFFFFD700Alt|r + ЛКМ по иконке способности союзника отправляет в выбранный канал имя игрока и статус способности: готова или оставшееся время перезарядки. Требуется включённое отображение способностей союзников."

L["ui.announcements.ability_ready"] = "%s у %s готова"

L["ui.announcements.ability_cooldown"] = "%s у %s перезаряжается: %d сек."

L["ui.announcements.ability_pending"] = "%s у %s: время перезарядки уточняется"



L["ui.plates_auras.spell_filter"] = "Название или ID"
L["ui.search.placeholder"] = "Найти раздел…"

L["ui.search.hint"] = "Быстрый переход"

L["ui.search.examples"] = "Например: ауры, чат, таймеры"

L["ui.search.retry"] = "Попробуйте другое название раздела"

L["ui.search.loading"] = "Поиск…"

L["ui.search.empty"] = "Ничего не найдено"

L["ui.search.unavailable"] = "Не удалось выполнить поиск. Откройте его снова."

L["ui.cc.tenths_locations_help"] = "Отметьте места, где нужно показывать только целые секунды."

L["ui.cc.location.nameplateGCD"] = "GCD на индикаторах здоровья"

L["ui.nameplates.gcd_anchor"] = "Крепление"

L["ui.nameplates.gcd_left"] = "Слева от неймплейта"

L["ui.nameplates.gcd_right"] = "Справа от неймплейта"

L["ui.nameplates.gcd_size"] = "Размер иконки"

L["ui.nameplates.gcd_zoom"] = "Обрезка иконки (%)"

L["ui.system.reload_note"] = "После применения потребуется перезагрузка интерфейса."

L["ui.system.debug"] = "Отладка"

L["ui.chat.menu_on_input"] = "Показывать при строке ввода"

L["ui.chat.edge_layout"] = "Чат у края экрана"

L["ui.chat.edge_layout_desc"] = "Позволяет прижать фон окна чата вплотную к левому или правому краю и низу экрана. Строка ввода появляется сверху вместо вкладок; после ввода вкладки возвращаются. Кнопка общения располагается со стороны центра экрана. Информационная панель временно отключается."

L["ui.chat.edge_layout_databar"] = "Работа информационной панели приостановлена, поскольку включён режим «Чат у края экрана». После отключения режима панель вернётся к прежним настройкам."

L["ui.loot_history.disable_auto_open"] = "Не открывать окно автоматически"

L["ui.loot_history.disable_auto_open_desc"] = "Не открывать историю добычи при разролле. История продолжает записываться; окно можно открыть кнопкой или командой /loot."

L["ui.plates_auras.reset_all"] = "Сбросить всё"

L["ui.nameplates.distance_reset_confirm"] = "Сбросить все настройки дистанции до неймплейта для %s?\n\nПозиция, привязка к имени, шрифт, контур и тень вернутся к значениям по умолчанию."

L["ui.plates_auras.second_control"] = "Дополнительная иконка контроля"
L["ui.plates_auras.second_control_note"] = "Рядом с основной иконкой отображается второй по приоритету эффект контроля."
L["ui.plates_auras.native_colors"] = "Оригинальные цвета рамок"

L["ui.plates_auras.native_colors_desc"] = "Стандартная рамка Blizzard у дебаффов: магия — синяя, проклятие — фиолетовая, болезнь — коричневая, яд — зелёная, без типа рассеивания — красная. Цвет определяется самой аурой. Полезные эффекты остаются без этой рамки."

L["ui.plates_auras.reset_all_confirm"] = "Сбросить все настройки отображения аур для %s?\n\nРазмеры, позиции, управление видимостью и оформление вернутся к значениям по умолчанию. Настройки заклинаний и другого типа индикаторов сохранятся."

L["ui.plates_auras.position_parent"] = "привязка: %s"

L["ui.plates_auras.position_plate"] = "к индикатору"

L["ui.plates_auras.position_shared_note"] = "Позиция общая с категорией «%s». Изменение смещения перемещает обе группы."

L["ui.visibility.alt_key"] = "Клавиша Alt Mod"
L["ui.visibility.alt_help"] = "Удерживайте клавишу для показа выбранных элементов. Обычная клавиша заменяет своё действие в игре, пока режим включён. Esc при назначении возвращает Alt."
L["ui.visibility.alt_text"] = "Текст здоровья и маны"
L["ui.visibility.alt_chat"] = "Панель чата"
L["ui.visibility.shared_key_note"] = "Можно назначить одну и ту же кнопку на все типы видимости - они будут переключаться вместе."

L["ui.visibility.blacklist_required"] = "Для включения нужен активный чёрный список аур персонажа или группы."
L["ui.visibility.frame_auras_desc"] = "Управляет аурами на рамках, отмеченных в «Ауры → Ауры на рамках → Скрыть ауры». Сначала ауры видны. Первое нажатие скрывает их, повторное показывает. Чёрные списки действуют независимо."
L["ui.visibility.frame_auras_required"] = "Включите «Ауры → Ауры на рамках → Скрыть ауры» и отметьте хотя бы одну рамку."

L["ui.addon_purpose.internal_cooldowns"] = "Показывает срабатывания и внутренние перезарядки предметов в окне персонажа и на панели действий."

L["ui.addon_management.open"] = "Открыть модификации"

L["ui.plates_auras.spell_priority_note"] = "Приоритет внутри категории: 1 - самый высокий"

L["ui.plates_auras.duplicate_spell_type"] = "Дублировать в другую категорию"
L["ui.plates_auras.copy_from"] = "Копия из категории «%s»"
L["ui.plates_auras.remove_copy"] = "Удалить копию"
L["ui.plates_auras.move_spell"] = "Переместить в другую категорию"

L["ui.plates_auras.custom_spell_priority"] = "Пользовательский приоритет заклинания"

L["ui.plates_auras.additional_elvui_note"] = "ElvUI меняет размер индикаторов, например при выборе цели. Эти настройки компенсируют такое поведение."

L["ui.plates_auras.additional_elvui"] = "Дополнительные настройки ElvUI"

L["ui.plates_auras.preview_enemy"] = "Противник"

L["ui.plates_auras.control"] = "Контроль"

L["ui.plates_auras.cast"] = "Немота"

L["ui.plates_auras.mobility"] = "Контроль передвижения"

L["ui.plates_auras.other"] = "Боевые эффекты"

L["ui.loot_preview.necklace"] = "Поврежденное ожерелье"

L["ui.loot_preview.orb"] = "Ледяной шар"

L["ui.automation.choose_quality"] = "Выберите качество предмета"

L["ui.bags.quick_open"] = "Быстрое открытие"
L["ui.bags.open_all"] = "Открывать все сумки"
L["ui.bags.open_all_desc"] = "Клавиша рюкзака открывает и закрывает все сумки."
L["ui.bindings.replace_key"] = "Клавиша %s уже назначена для действия «%s». Переназначить её?"
L["ui.bags.search"] = "Строка поиска"

L["ui.bags.sorting"] = "Сортировка сумок"

-- Chat data text labels and tooltip content.

L["ChatData_AFK"] = "АФК"

L["ChatData_Achievement"] = "Достижения"

L["ChatData_Armor"] = "Броня"

L["ChatData_Attack Power"] = "Сила атаки"

L["ChatData_Avoidance"] = "Избегание атак"

L["ChatData_Avoidance Breakdown"] = "Распределение защиты"

L["ChatData_Bags"] = "Сумки"

L["ChatData_Character: "] = "Персонаж: "

L["ChatData_Combat Time"] = "Время боя"

L["ChatData_Coords"] = "Координаты"

L["ChatData_Crit Chance"] = "Критический удар"

L["ChatData_DND"] = "ДНД"

L["ChatData_Deficit:"] = "Убыток:"

L["ChatData_Download"] = "Получено"

L["ChatData_Durability"] = "Прочность"

L["ChatData_Earned:"] = "Заработано"

L["ChatData_FPS"] = "FPS"

L["ChatData_Friends"] = "Друзья"

L["ChatData_Friends List"] = "Список друзей"

L["ChatData_Gold"] = "Золото"

L["ChatData_Guild"] = "Гильдия"

L["ChatData_HP"] = "+ Исцел."

L["ChatData_Haste"] = "Скорость"

L["ChatData_Hit"] = "Меткость"

L["ChatData_Hold Shift + Right Click:"] = "Shift + ПКМ:"

L["ChatData_Honorable Kills"] = "Почётные убийства"

L["ChatData_Latency"] = "Задержка"

L["ChatData_Left Click:"] = "ЛКМ:"

L["ChatData_MS"] = "MS"

L["ChatData_Mana Regen"] = "Восполнение маны"

L["ChatData_Memory"] = "Память"

L["ChatData_Miss Chance"] = "Вероятность промаха"

L["ChatData_Mitigation By Level: "] = "Снижение на уровне: "

L["ChatData_More addons: %d"] = "Других аддонов: %d"

L["ChatData_No Guild"] = "Нет гильдии"

L["ChatData_None"] = "Нет"

L["ChatData_Profit:"] = "Прибыль:"

L["ChatData_Reload UI"] = "Перезагрузить интерфейс"

L["ChatData_Reset Counters: Hold Shift + Left Click"] = "Сбросить счётчики: Shift + ЛКМ"

L["ChatData_Reset Data: Hold Shift + Right Click"] = "Сбросить данные: Shift + ПКМ"

L["ChatData_Resilience"] = "Устойчивость"

L["ChatData_SP"] = "+ Закл."

L["ChatData_SarychUI Config"] = "Настройки SarychUI"

L["ChatData_Saved Dungeon(s)"] = "Сохраненнные подземелья"

L["ChatData_Saved Raid(s)"] = "Сохраненные рейды"

L["ChatData_Server: "] = "На сервере:"

L["ChatData_Session:"] = "За сеанс:"

L["ChatData_Spell/Heal Power"] = "Сила заклинаний / исцеления"

L["ChatData_Spent:"] = "Потрачено:"

L["ChatData_Time"] = "Время"

L["ChatData_Toggle Configuration"] = "Конфигурация"

L["ChatData_Total: "] = "Всего: "

L["ChatData_Unhittable:"] = "Полная защита от ударов"

L["ChatData_Upload"] = "Отправлено"

L["ChatData_Wintergrasp"] = "Озеро Ледяных Оков"

L["ChatData_lvl"] = "ур."



-- Native settings labels, independent of the game client locale.

L["RaidRoll_Allow_Extra_Rolls"] = "Разрешить дополнительные броски"

L["RaidRoll_Allow_all_rolls"] = "Принимать все броски (например, 1–50)"

L["RaidRoll_Announce_winner_to_guild"] = "Объявлять победителя гильдии"

L["RaidRoll_Auto_Announce_Count"] = "Автоматически объявлять отсчёт"

L["RaidRoll_Auto_Close_Window"] = "Автоматически закрывать окно"

L["RaidRoll_Automatically_open_window_when_new_loot_is_found"] = "Открывать окно при появлении новой добычи"

L["RaidRoll_Catch_Unannounced_Rolls"] = "Отслеживать броски без объявления"

L["RaidRoll_Enable_Alt_Mode"] = "Режим альтернативных персонажей"

L["RaidRoll_Enable_EPGP_mode"] = "Включить режим EPGP"

L["RaidRoll_Enable_threshold_levels"] = "Включить пороговые значения"

L["RaidRoll_General_Settings"] = "Общие настройки"

L["RaidRoll_Give_Higher_Ranks_Priority"] = "Приоритет высоких рангов"

L["RaidRoll_Guild_Rank"] = "Ранги гильдии"

L["RaidRoll_Multi_Rollers"] = "Отслеживать повторные броски"

L["RaidRoll_No_countdown"] = "Без обратного отсчёта"

L["RaidRoll_Not_in_Guild"] = "Не в гильдии"

L["RaidRoll_Number not required"] = "Не требовать число в ставке"

L["RaidRoll_RR_Enable3Messages"] = "Использовать третье сообщение"

L["RaidRoll_RR_WotLK_Dung_Only"] = "Только подземелья WotLK (английские названия)"

L["RaidRoll_Raid_Roll_Display_Settings"] = "Отображение"

L["RaidRoll_Raid_Roll_EPGP_Settings"] = "Настройки EPGP"

L["RaidRoll_Raid_Roll_Misc_Settings"] = "Дополнительно"

L["RaidRoll_Receive_loot_messages_from_guild"] = "Получать сообщения о добыче от гильдии"

L["RaidRoll_Set_Extra_Rank_Width"] = "Дополнительная ширина ранга"

L["RaidRoll_Set_Msg1"] = "Первое сообщение"

L["RaidRoll_Set_Msg2"] = "Второе сообщение"

L["RaidRoll_Set_Msg3"] = "Третье сообщение"

L["RaidRoll_Set_Rolling_Time"] = "Время розыгрыша"

L["RaidRoll_Set_Scale"] = "Масштаб окна"

L["RaidRoll_Show_Class_Colors"] = "Показывать цвета классов"

L["RaidRoll_Show_Group_Beside_Name"] = "Показывать номер группы"

L["RaidRoll_Show_Rank_Beside_Name"] = "Показывать ранг рядом с именем"

L["RaidRoll_Track_Bids"] = "Отслеживать ставки !bid"

L["RaidRoll_Track_EPGPSays"] = "Отслеживать сообщения !epgp"

L["RaidRoll_Use_Item_Brackets"] = "Используйте [item] для ссылки на предмет в сообщении."

L["RaidRoll_Use_officer_channel"] = "Использовать офицерский канал"

L["RaidRoll_Main"] = "Основное"

L["RaidRoll_Messages"] = "Сообщения"

L["RaidRoll_Priorities"] = "Приоритеты"

L["RaidRoll_LootWindow"] = "Окно добычи"

L["Loot_Need"] = "Мне это нужно"

L["Loot_Greed"] = "Не откажусь"

L["Loot_Disenchant"] = "Распылить"

L["Loot_Pass"] = "Отказаться"

L["UI_Accept"] = "Принять"





-- General

L["SarychUI"] = "SarychUI"

L["General"] = "Общее"

L["Enable"] = "Включить"

L["Disable"] = "Отключить"

L["Enabled"] = "Включено"

L["Disabled"] = "Выключено"

L["Yes"] = "Да"

L["No"] = "Нет"

L["Settings"] = "Настройки"

L["Options"] = "Опции"

L["Reset"] = "Сбросить"

L["Default"] = "По умолчанию"



-- Система / нативный Lua Runtime

L["System"] = "Система"

L["System_Overview"] = "Обзор"

L["Options_Keybind_Group"] = "Открытие настроек по клавише"

L["Options_Keybind_Enable"] = "Включить открытие настроек по клавише"

L["Options_Keybind_Key"] = "Клавиша открытия настроек"

L["Options_Keybind_Desc"] = "Нажмите назначенную клавишу, чтобы открыть или закрыть настройки SarychUI. Чтобы убрать бинд, нажмите кнопку назначения, затем Escape."

L["Dll_Detection_Header"] = "Обнаружение DLL"

L["Dll_Status_Detected"] = "Обнаружен"

L["Dll_Status_Supported"] = "Поддерживается"

L["Dll_Status_Incompatible"] = "Несовместим"

L["Dll_Status_Inactive"] = "Неактивен"

L["Dll_Status_NotDetected"] = "Не обнаружен"

L["Dll_Status_Checking"] = "Проверка..."

L["Dll_Status_NoMarker"] = "Нет Lua-маркера"

L["Dll_Status_ApiDetected"] = "API обнаружен"

L["Dll_Status_WaitingNameplates"] = "Ожидает неймплейты"

L["Lockdown_Debug_Group"] = "Дополнительная проверка"

L["Lockdown_Debug_Enable"] = "Включить"

L["Lockdown_Debug_Note"] = "|cFFFFD700Примечание:|r включайте по просьбе Сарыча. Обычный бой и фоновые блокировки без этой настройки не вызывают отчёт."

L["Lockdown_Debug_Desc"] = "Диагностика блокировок и связанных Lua-ошибок. При выключенной настройке отчёт появляется только при штатном окне блокировки аддона или окне Lua-ошибки с включёнными «Ошибками сценариев Lua»."

L["Options_InCombat_Group"] = "Разрешить открытие настроек в бою"

L["Options_InCombat_Enable"] = "Разрешить"

L["Options_InCombat_Desc"] = "|cffff8800Внимание:|r в бою настройки могут вызвать ошибки интерфейса и помешать действиям персонажа."

L["Options_InCombat_Note"] = "|cFFFFD700Примечание:|r окно настроек может обращаться к защищённым элементам UI. В бою это иногда приводит к блокировкам действий, конфликтам с другими аддонами и потере фокуса на персонаже. Для обычной игры лучше оставлять выключенным."





-- Modules

L["Modules"] = "Модули"

L["Auto Confirm"] = "Авто подтверждение"

L["Crowd Control"] = "Контроль"

L["Cooldown Text"] = "Перезарядка и таймеры"

L["Font_Path"] = "Путь к шрифту"

L["Font_Path_Desc"] = "Полный путь к .ttf (пример: Fonts\\FRIZQT__.TTF)"

L["Font_Flags"] = "Стиль шрифта"

L["Font_Flags_Desc"] = "Варианты: NONE, OUTLINE, THICKOUTLINE, MONOCHROMEOUTLINE"

L["Font_Size_Small"] = "Размер текста (< 60 сек)"

L["Font_Size_Small_Desc"] = "До 60 секунд. Размер задан для иконки шириной 36. Текст масштабируется вместе с иконкой."

L["Font_Size_Medium"] = "Размер текста (1:00–9:59)"

L["Font_Size_Medium_Desc"] = "От 1:00 до 9:59. Размер задан для иконки шириной 36. Текст масштабируется вместе с иконкой."

L["Font_Size_Large"] = "Размер текста (от 10 мин)"

L["Font_Size_Large_Desc"] = "От 10 минут. Размер задан для иконки шириной 36. Текст масштабируется вместе с иконкой."

L["Default_Color"] = "Цвет текста по умолчанию"

L["Appearance"] = "Внешний вид"

L["Display_Conditions"] = "Условия отображения"

L["Behavior"] = "Поведение"

L["Min_Scale"] = "Минимальный масштаб"

L["Min_Scale_Desc"] = "Не показывать текст, если итоговый масштаб иконки меньше"

L["Min_Icon_Size"] = "Минимальный размер иконки"

L["Min_Icon_Size_Desc"] = "Не показывать текст, если ширина/высота иконки меньше"

L["CC_PartyAbilitiesExempt"] = "Исключение для расширения \"Отслеживание перезарядок\""

L["CC_PartyAbilitiesExempt_Desc"] = "Показывать таймер на иконках способностей группы без учёта минимального масштаба и размера иконки."

L["Hide_On_GCD"] = "Не отображать при ГКД"

L["Hide_On_GCD_Desc"] = "Скрывать текст кулдауна на способностях с глобальным временем восстановления (ГКД ~1.5 сек)"

L["Chat"] = "Окно чата"

L["Error Filter"] = "Фильтр ошибок"

L["Frame"] = "Рамки персонажей"

L["Frames"] = "Рамки персонажей"

L["Auras"] = "Ауры"

L["Frame Auras"] = "Ауры на рамках"

L["Character Auras"] = "Ауры персонажа"

L["Focus Combo Points"] = "Серия приёмов на фокусе"

L["Focus Combo Points Desc"] = "Показывать накопленные на фокусе комбопоинты на его фрейме."

L["Poison Icons"] = "Иконки вместо оружия"

L["Poison Icons Desc"] = "Показывать иконку яда или усиления оружия шамана вместо иконки оружия среди временных эффектов."

L["Added by suggestion: Hannahmckay"] = "Добавлено по предложению: Hannahmckay"

L["MainMenuBar"] = "Панель действий"

L["MainMenuBar_Description"] = "Настройка панели действий с управлением горячими клавишами и названиями макросов."

L["Enable_Module"] = "Включить модуль"

L["Enable_Module_Desc"] = "Включить или отключить модуль панели действий полностью."

L["Hotkeys"] = "Горячие клавиши"

L["Color Indication"] = "Цветовая индикация"

L["Color_Indication_Enabled"] = "Включить цветовую индикацию"

L["Color_Indication_Enabled_Desc"] = "Включить или отключить цветовую индикацию кнопок панели действий"

L["Color_Indication_Color"] = "Цвет и интенсивность"

L["Color_Indication_Color_Desc"] = "Выберите цвет индикации. Прозрачность в окне выбора регулирует интенсивность эффекта."

L["Color_Cooldown_Enabled"] = "Обесцвеченный при кулдауне"

L["Color_Cooldown_Enabled_Desc"] = "Делать кнопки серыми при кулдауне больше 1.5 секунд"

L["Color_Cooldown_Alpha"] = "Прозрачность при кулдауне"

L["Color_Cooldown_Alpha_Desc"] = "Прозрачность кнопок при кулдауне (0 - невидимый, 1 - дефолт)"

L["Color_Mana_Enabled"] = "Синий цвет при недостатке ресурса"

L["Color_Mana_Enabled_Desc"] = "Делать кнопки синими при недостатке маны, энергии или ярости"

L["Color_Range_Enabled"] = "Красный цвет вне радиуса"

L["Color_Range_Enabled_Desc"] = "Делать кнопки красными когда цель вне радиуса действия"

L["Color_Unusable_Enabled"] = "Темно-серый цвет при недоступности"

L["Color_Unusable_Enabled_Desc"] = "Делать кнопки темно-серыми когда способность недоступна"

L["Interface"] = "Интерфейс"

L["Visual"] = "Текст"

L["Hide_Hotkeys"] = "Скрыть горячие клавиши"

L["Hide_Hotkeys_Desc"] = "Скрыть горячие клавиши на кнопках панели действий"

L["Show_In_Combat"] = "Показывать во время боя"

L["Show_In_Combat_Desc"] = "Показывать горячие клавиши во время боя, даже если они скрыты"

L["Show_On_Alt"] = "Показывать при нажатии {SUI_MODIFIER}"

L["Show_On_Alt_Desc"] = "Показывать горячие клавиши при зажатой клавише {SUI_MODIFIER}"

L["Show_With_Target"] = "Показывать при выбранной цели"

L["Show_With_Target_Desc"] = "Показывать горячие клавиши (при скрытии по настройке), пока выбрана цель; при снятии цели снова скрываются. Работает вместе с показом в бою и при {SUI_MODIFIER}. На названия макросов не влияет."

L["Fade_After_Combat"] = "Плавное появление/исчезновение"

L["Fade_After_Combat_Desc"] = "Плавное появление горячих клавиш при входе в бой и плавное скрытие при выходе. На {SUI_MODIFIER} и смену цели не влияет."

L["Fade_Time"] = "Время появления"

L["Fade_Time_Desc"] = "Время плавного появления/исчезновения горячих клавиш (в секундах)"

L["Macros"] = "Макросы"

L["Hide_Macro_Names"] = "Скрыть название макросов"

L["Hide_Macro_Names_Desc"] = "Скрыть названия макросов на кнопках панели действий"



-- Appearance settings

L["Appearance"] = "Внешний вид"

L["Hide_Gryphons"] = "Скрыть грифонов"

L["Hide_Gryphons_Desc"] = "Скрыть грифонов по бокам панели действий"

L["Hide_ActionBar_Backgrounds"] = "Скрыть фоновые текстуры панелей действий"

L["Hide_ActionBar_Backgrounds_Desc"] = "Скрыть фоновые текстуры основных панелей действий"

L["Hide_Secondary_Panels_Backgrounds"] = "Скрыть фоновые текстуры панелей: форм, питомца, обладания"

L["Hide_Secondary_Panels_Backgrounds_Desc"] = "Скрыть фоновые текстуры панелей смены форм, питомца и обладания"

L["Hide_MaxLevel_Bar"] = "Скрыть полосу максимального уровня"

L["Hide_MaxLevel_Bar_Desc"] = "Скрыть полосу максимального уровня"

L["Hide_Keyring_Button"] = "Скрыть кнопку связки ключей"

L["Hide_Keyring_Button_Desc"] = "Скрыть кнопку связки ключей"

L["Hide_Page_Buttons"] = "Скрыть кнопки переключения страниц"

L["Hide_Page_Buttons_Desc"] = "Скрыть кнопки переключения страниц (стрелки вверх/вниз)"

L["Hide_Page_Numbers"] = "Скрыть номера страниц по умолчанию"

L["Hide_Page_Numbers_Desc"] = "Скрыть номера страниц по умолчанию"

L["Show_Page_Numbers_In_Combat"] = "Показывать во время боя"

L["Show_Page_Numbers_In_Combat_Desc"] = "Показывать номера страниц во время боя"

L["Show_Page_Numbers_On_Alt"] = "Показывать при нажатии {SUI_MODIFIER}"

L["Show_Page_Numbers_On_Alt_Desc"] = "Показывать номера страниц при зажатой клавише {SUI_MODIFIER}"

L["Page_Numbers_Fade_After_Combat"] = "Плавное появление/исчезновение"

L["Page_Numbers_Fade_After_Combat_Desc"] = "Плавное появление номеров страниц при входе в бой и плавное скрытие при выходе"

L["Page_Numbers_Fade_Time"] = "Время появления"

L["Page_Numbers_Fade_Time_Desc"] = "Время плавного появления/исчезновения номеров страниц (в секундах)"



-- Additional appearance settings

L["Button_Border_Alpha"] = "Прозрачность обводки кнопок"

L["Button_Border_Alpha_Desc"] = "Прозрачность обводки кнопок панели действий"

L["MicroMenu_Alpha"] = "Прозрачность кнопок микроменю"

L["MicroMenu_Alpha_Desc"] = "Прозрачность кнопок микроменю (кнопки персонажа, талантов и т.д.)"

L["Bags_Alpha"] = "Прозрачность сумок"

L["Bags_Alpha_Desc"] = "Прозрачность кнопок сумок на панели действий"

L["Hide_Reputation_Bar"] = "Скрыть полосу репутации"

L["Hide_Reputation_Bar_Desc"] = "Скрыть полосу репутации по умолчанию"

L["Show_Reputation_Bar_On_Alt"] = "Показывать при нажатии {SUI_MODIFIER}"

L["Show_Reputation_Bar_On_Alt_Desc"] = "Показывать полосу репутации при зажатой клавише {SUI_MODIFIER} (если отслеживается)"

L["Show_Reputation_Bar_On_Gain"] = "Показывать при изменении репутации"

L["Show_Reputation_Bar_On_Gain_Desc"] = "Временно показывает полосу репутации при получении или потере репутации."

L["Reputation_Bar_Fade_Time"] = "Плавность появления/исчезновения полосы репутации"

L["Reputation_Bar_Fade_Time_Desc"] = "Длительность анимации появления и исчезновения полосы репутации."

L["Reputation_Bar_Show_Time"] = "Время отображения полосы репутации"

L["Reputation_Bar_Show_Time_Desc"] = "Сколько секунд полоса репутации остается видимой после изменения репутации."

L["Hide_Experience_Bar"] = "Скрыть полосу опыта"

L["Hide_Experience_Bar_Desc"] = "Скрыть полосу опыта по умолчанию"

L["Show_Experience_Bar_On_Alt"] = "Показывать при нажатии {SUI_MODIFIER}"

L["Show_Experience_Bar_On_Alt_Desc"] = "Показывать полосу опыта при зажатой клавише {SUI_MODIFIER}"

L["Show_Experience_Bar_On_Gain"] = "Показывать при получении опыта"

L["Show_Experience_Bar_On_Gain_Desc"] = "Показывать полосу опыта при получении опыта"

L["Experience_Bar_Fade_Time"] = "Плавное появление/исчезновение"

L["Experience_Bar_Fade_Time_Desc"] = "Время плавного появления/исчезновения полосы опыта (в секундах)"

L["Experience_Bar_Show_Time"] = "Время отображения"

L["Experience_Bar_Show_Time_Desc"] = "Время отображения полосы опыта после получения опыта (в секундах)"



-- Side panels settings

L["Hide_Side_Panels"] = "Скрывать боковые панели"

L["Hide_Side_Panels_Desc"] = "Скрывать боковые панели и отображать при наведении курсора"

L["Show_Side_Panels_On_Alt"] = "Показывать при нажатии {SUI_MODIFIER}"

L["Show_Side_Panels_On_Alt_Desc"] = "Показывать боковые панели при зажатой клавише {SUI_MODIFIER}"



L["Hide Hotkeys"] = "Скрыть горячие клавиши"

L["Show in Combat"] = "Показывать в бою"

L["Show on Alt"] = "Показывать при {SUI_MODIFIER}"

L["Fade After Combat"] = "Исчезать после боя"

L["Fade Time"] = "Время исчезновения"

L["Hide Macro Names"] = "Скрыть названия макросов"

L["Color Indication Enabled"] = "Включить цветовую индикацию"

L["Cooldown Color"] = "Цвет кулдауна"

L["Cooldown Alpha"] = "Прозрачность кулдауна"

L["Mana Color"] = "Цвет маны"

L["Range Color"] = "Цвет дистанции"

L["Unusable Color"] = "Цвет недоступности"

L["Show Panels on Alt"] = "Показывать панели при {SUI_MODIFIER}"

L["Hide Gryphons"] = "Скрыть грифонов"

L["Hide Decorative Elements"] = "Скрыть декоративные элементы"

L["Hide Action Bar Backgrounds"] = "Скрыть фоновые текстуры панелей действий"

L["Hide Shapeshift Backgrounds"] = "Скрыть фоновые текстуры панели форм"

L["Hide Pet Bar Backgrounds"] = "Скрыть фоновые текстуры панели питомца"

L["Hide Possess Bar Backgrounds"] = "Скрыть фоновые текстуры панели обладания"

L["Hide Bonus Bar Textures"] = "Скрыть текстуры бонусной панели действий"

L["Hide Keyring Button"] = "Скрыть кнопку связки ключей"

L["Hide Page Buttons"] = "Скрыть кнопки переключения страниц"

L["Hide Max Level Bar"] = "Скрыть полосу максимального уровня"

L["Hide Page Numbers"] = "Скрыть номера страниц"

L["Show Page Numbers in Combat"] = "Показывать номера страниц в бою"

L["Show Page Numbers on Alt"] = "Показывать номера страниц при {SUI_MODIFIER}"

L["Page Numbers Fade After Combat"] = "Плавное исчезновение номеров страниц после боя"

L["Page Numbers Fade Time"] = "Время исчезновения номеров страниц"

L["Hide Exp Bar"] = "Скрыть полосу опыта"

L["Show Exp Bar on Alt"] = "Показывать полосу опыта при {SUI_MODIFIER}"

L["Show Exp Bar on Gain"] = "Показывать полосу опыта при получении"

L["Exp Bar Fade Time"] = "Время исчезновения полосы опыта"

L["Exp Bar Show Time"] = "Время отображения полосы опыта"

L["Hide Rep Bar"] = "Скрыть полосу репутации"

L["Show Rep Bar on Alt"] = "Показывать полосу репутации при {SUI_MODIFIER}"

L["Button Border Alpha"] = "Прозрачность обводки кнопок"

L["Micro Menu Alpha"] = "Прозрачность кнопок микроменю"

L["Button Border Alpha Enabled"] = "Включить прозрачность обводки кнопок"

L["Micro Menu Alpha Enabled"] = "Включить прозрачность кнопок микроменю"

L["Minimap"] = "Миникарта"

L["Nameplates"] = "Неймплейты"

L["Plates Auras"] = "Ауры на индикаторах здоровья"

L["Health Indicators"] = "Индикаторы здоровья"

L["Health Indicators Desc"] = "Выбор системы индикаторов здоровья / nameplates."

L["Health Indicator Type"] = "Тип индикаторов здоровья"

L["Health Indicator Type Desc"] = "ElvUI - встроенные nameplates ElvUI. Стандартный внешний вид - стандартные индикаторы Blizzard."

L["Nameplate Scale"] = "Масштаб"

L["Nameplate Scale Desc"] = "Масштаб стандартных индикаторов здоровья WoW."

L["Classic WoW Nameplates"] = "Стандартный внешний вид"

L["ElvUI Nameplates"] = "ElvUI"

L["Plates Auras Profile Edit"] = "Сейчас редактируются параметры для режима: %s"

L["Health Indicators Reload Notice"] = "Для полного применения изменения типа индикаторов здоровья необходимо перезагрузить интерфейс."

L["Open ElvUI NamePlates Settings"] = "Настройки"

L["Open ElvUI NamePlates Settings Desc"] = "Открыть окно настроек ElvUI NamePlates (/enp)."

L["Map"] = "Карта мира"

L["World Map"] = "Карта мира"

L["Map Pan Button"] = "Перемещение карты"

L["Map Pan Button Desc"] = "Кнопка мыши для перемещения увеличенной карты. Колёсико масштабирует независимо."

L["Left Mouse Button"] = "Левая кнопка мыши"

L["Middle Mouse Button"] = "Средняя кнопка мыши"

L["Right Mouse Button"] = "Правая кнопка мыши"

L["Map Zone Info"] = "Информация о зоне"

L["Map Zone Info Desc"] = "Рекомендуемый уровень, рыбалка, территория и список подземелий на карте мира."

L["Map Reset Layout"] = "Не запоминать положение"

L["Map Reset Layout Desc"] = "Каждое открытие карты сбрасывает положение и масштаб на значения по умолчанию."

L["Map Fade On Move"] = "Прозрачность при движении"

L["Map Fade On Move Desc"] = "Карта становится прозрачнее, пока персонаж идёт. Наведение мыши возвращает обычную непрозрачность."

L["Map Pan Speed"] = "Чувствительность перемещения"

L["Map Pan Speed Desc"] = "Насколько сильно сдвигается карта при перетаскивании с зажатой кнопкой перемещения."

L["Map Fog Transparency"] = "Прозрачность тумана войны"

L["Map Fog Transparency Desc"] = "Насколько прозрачны неисследованные области после раскрытия тумана войны."

L["Map Fog Style"] = "Стиль тумана"

L["Map Fog Style Desc"] = "Цвет неисследованных областей после раскрытия тумана войны."

L["Map Fog Style Standard"] = "Стандартный"

L["Map Fog Style Leatrix"] = "Стиль тумана Leatrix"

L["atlas_tracking_title_text"] = "Показать:"

L["show_instance_text"] = "Входы в подземелья"

L["show_taxinode_alliance_text"] = "Полеты Альянса"

L["show_taxinode_horde_text"] = "Полеты Орды"

L["show_taxinode_continent_alliance_text"] = "Корабли Альянса"

L["show_taxinode_continent_horde_text"] = "Дирижабли Орды"

L["show_zonelevel_text"] = "Уровни локаций"

L["Map Coordinates"] = "Координаты"

L["Map POI Spirit"] = "Целители душ"

L["Map POI Crossings"] = "Переходы зон"

L["Map Cursor"] = "Курсор"

L["Map Player"] = "Игрок"

L["Instances"] = "Подземелья"

L["%d-man"] = "%d-чел."

L["Map Quest Objectives"] = "Цели задания"

L["Map Objectives Hidden"] = "Скрыть полностью"

L["Map Objectives Blobs"] = "Только области на карте"

L["Maps Conflict Warning"] = "Карта SarychUI отключена: включён отдельный аддон %s. Отключите его в списке аддонов."

L["Open Carbonite Settings"] = "Открыть настройки Carbonite"

L["SarychUI Thanks"] = "|cFFFFD700Благодарности:|r Hannahmckay, Dismoral (Евгений), gluconaft, Vuren, rtr_, bezdomen, textenter, Avdosy, suprematist, snippi, bonjourepta"

L["ui.info.boosty_supporters"] = "|cFFF15F2Cboosty:|r fp, Avdosy, big enough, bezdomen"

L["Nameplate Distance"] = "Включить отображение дистанции"

L["Nameplate Distance Desc"] = "Работает только при наличии nameplate_range.dll. Статус: Система."

L["Nameplate Distance Tab"] = "Дистанция до неймплейта"

L["Nameplate Distance Font Desc"] = "Шрифт текста дистанции на неймплейте."

L["Nameplate Distance Font Size Desc"] = "Размер текста дистанции."

L["Nameplate Distance Offset X Desc"] = "Горизонтальное смещение текста дистанции."

L["Nameplate Distance Offset Y Desc"] = "Вертикальное смещение текста дистанции."

L["Font Size"] = "Размер шрифта"

L["Position X"] = "Позиция X"

L["Position Y"] = "Позиция Y"

L["Font Outline"] = "Граница шрифта"

L["Nameplate Distance Font Outline Desc"] = "Стиль контура текста дистанции (как в ElvUI NamePlates)."

L["Shadow X"] = "Тень X"

L["Shadow Y"] = "Тень Y"

L["Nameplate Distance Shadow X Desc"] = "Горизонтальное смещение тени текста."

L["Nameplate Distance Shadow Y Desc"] = "Вертикальное смещение тени текста."

L["None"] = "Без границы"

L["Reload UI"] = "Перезагрузить интерфейс"

L["Reload UI Desc"] = "Выполнить /reload для применения изменений."

L["Tools"] = "Инструменты и утилиты"

L["EasyGlyph"] = "Иконки символов"

L["EasyGlyph_Enable"] = "Заменять иконки символов"

L["EasyGlyph_Desc"] = "Показывает игровые иконки способностей вместо стандартных значков символов в Talented, окне символов и на предметах."

L["EasyGlyph_SkipItems"] = "Не изменять на предметах"

L["EasyGlyph_SkipItems_Desc"] = "Оставляет стандартные иконки на предметах в сумках, у торговцев и в других окнах. В окне символов замена сохраняется."



-- Module Descriptions

L["Auto Confirm module automatically confirms various dialogs."] = "Модуль автоматически подтверждает различные диалоги."

L["Crowd Control module displays CC effects on your screen."] = "Модуль отображает эффекты контроля на экране."

L["Chat module enhances the chat interface with additional features."] = "Модуль улучшает интерфейс чата дополнительными функциями."

L["Error Filter module filters out annoying error messages."] = "Модуль фильтрует надоедливые сообщения об ошибках."

L["Frame module allows you to move and customize unit frames."] = "Модуль позволяет перемещать и настраивать фреймы юнитов."

L["Main Menu Bar module customizes the main action bar."] = "Модуль настраивает главную панель действий."

L["Minimap module enhances and customizes the minimap."] = "Модуль улучшает и настраивает миникарту."

L["Plates Auras module displays auras on nameplates."] = "Модуль отображает ауры на индикаторах здоровья."

L["Tools module provides various utility functions."] = "Модуль предоставляет различные полезные функции."



-- Module description keys for options

L["Frames_Description"] = "Настройки модификаций фреймов"

L["Auras_Description"] = "Скрытие аур, подсветка развеивания и управление баффами персонажа"

L["Minimap_Description"] = "Настройка миникарты"

L["Chat_Description"] = "Настройка чата и сообщений"

L["Tools_Description"] = "Различные инструменты и утилиты"

L["MainMenuBar_Description"] = "Настройка главной панели команд и панелей действий"

L["CooldownText_Description"] = "Настройка отображения текста перезарядки и таймеров"

L["Automation_Description"] = "Автоматизация различных игровых действий"



-- Auto Confirm

L["Confirm Loot"] = "Подтверждать лут"

L["Automatically confirm loot rolls."] = "Автоматически подтверждать броски на предметы."

L["Confirm Bind"] = "Подтверждать привязку"

L["Automatically confirm binding items."] = "Автоматически подтверждать привязку предметов."

L["Confirm Delete"] = "Подтверждать удаление"

L["Automatically confirm item deletion."] = "Автоматически подтверждать удаление предметов."

L["Confirm Quest"] = "Подтверждать квесты"

L["Automatically confirm quest dialogs."] = "Автоматически подтверждать диалоги квестов."



-- Crowd Control

L["Show Icon"] = "Показывать иконку"

L["Show CC icon when you are affected by crowd control."] = "Показывать иконку при воздействии эффектов контроля."

L["Icon Size"] = "Размер иконки"

L["Size of the CC icon."] = "Размер иконки контроля."

L["Icon Position"] = "Позиция иконки"

L["Position of the CC icon on screen."] = "Позиция иконки контроля на экране."

L["Show Timer"] = "Показывать таймер"

L["Show remaining time on CC effects."] = "Показывать оставшееся время эффектов контроля."



-- Chat

L["Chat Bar"] = "Панель чата"

L["Enable chat bar with quick channel buttons."] = "Включить панель чата с быстрыми кнопками каналов."

L["Position"] = "Позиция"

L["Chat bar position."] = "Позиция панели чата."

L["Timestamps"] = "Временные метки"

L["Show timestamps in chat."] = "Показывать временные метки в чате."

L["Class Colors"] = "Цвета классов"

L["Color player names by class."] = "Окрашивать имена игроков по классу."

L["Short Channel Names"] = "Короткие названия каналов"

L["Use abbreviated channel names."] = "Использовать сокращённые названия каналов."



-- Error Filter

L["Filters"] = "Фильтры"

L["Configure which errors to filter."] = "Настроить какие ошибки фильтровать."



-- Frame

L["Move Frames"] = "Перемещать фреймы"

L["Allow moving unit frames."] = "Разрешить перемещение фреймов юнитов."

L["Combat Indicator"] = "Индикатор боя"

L["Show combat indicator on frames."] = "Показывать индикатор боя на фреймах."

L["Size"] = "Размер"

L["Frame Text"] = "Текст фрейма"

L["Show Name"] = "Показывать имя"

L["Show Level"] = "Показывать уровень"

L["Show Class"] = "Показывать класс"



-- Main Menu Bar

L["Hide Art"] = "Скрыть оформление"

L["Hide background art from the main menu bar."] = "Скрыть фоновое оформление главного меню."

L["Hide Gryphons"] = "Скрыть грифонов"

L["Hide the gryphon decorations."] = "Скрыть украшения с грифонами."

L["Show Buttons"] = "Показывать кнопки"

L["Configure which buttons to show."] = "Настроить какие кнопки показывать."



-- Minimap

L["Shape"] = "Форма"

L["Minimap shape (square or round)."] = "Форма миникарты (квадрат или круг)."

L["Square"] = "Квадрат"

L["Round"] = "Круг"

L["Zoom"] = "Зум"

L["Enable zoom buttons."] = "Включить кнопки зума."



-- Plates Auras

L["Show Buffs"] = "Показывать баффы"

L["Display buffs on nameplates."] = "Отображать баффы на неймплейтах."

L["Show Debuffs"] = "Показывать дебаффы"

L["Display debuffs on nameplates."] = "Отображать дебаффы на неймплейтах."

L["Max Icons"] = "Макс. иконок"

L["Maximum number of icons to display."] = "Максимальное количество иконок для отображения."

L["Only Mine"] = "Только мои"

L["Only show auras cast by you."] = "Показывать только ауры наложенные вами."

L["Show Duration"] = "Показывать длительность"

L["Display remaining duration on auras."] = "Отображать оставшуюся длительность аур."

L["Spell Settings"] = "Настройки заклинаний"

L["Visibility"] = "Видимость"

L["Show this spell on nameplates"] = "Показывать это заклинание на неймплейтах. Все ранги с тем же названием тоже учитываются."

L["Spell ID All Ranks Desc"] = "ID заклинания. Остальные ранги с тем же названием подхватываются автоматически."

L["Spell Type"] = "Тип заклинания"

L["Type"] = "Тип"

L["Spell Priority"] = "Приоритет заклинания"

L["Custom Priority"] = "Пользовательский приоритет"

L["Priority"] = "Приоритет"

L["Higher priority spells will take precedence regardless of duration"] = "Заклинания с более высоким приоритетом будут иметь приоритет независимо от длительности"

L["immunities"] = "Невосприимчивость"

L["cc"] = "Контроль"

L["silence"] = "Немота"

L["interrupts"] = "Прерывания"

L["roots"] = "Обездвиживание"

L["disarm"] = "Обезоруживание"

L["buffs_defensive"] = "Защитные усиления"

L["buffs_offensive"] = "Атакующие усиления"

L["buffs_other"] = "Прочие усиления"

L["snare"] = "Замедления"

L["cast"] = "Заклинания"

L["other"] = "Способности игрока"



-- Tools

L["ESC to OK"] = "ESC как OK"

L["Allow ESC key to confirm dialogs."] = "Разрешить клавише ESC подтверждать диалоги."

L["No Combat Errors"] = "Без ошибок в бою"

L["Hide errors during combat."] = "Скрывать ошибки во время боя."



-- Positions

L["Top"] = "Верх"

L["Bottom"] = "Низ"

L["Left"] = "Лево"

L["Right"] = "Право"

L["Center"] = "Центр"

L["Top Left"] = "Верх слева"

L["Top Right"] = "Верх справа"

L["Bottom Left"] = "Низ слева"

L["Bottom Right"] = "Низ справа"



-- Chat Copying

L["Enable_Chat_Copy_On_Ctrl_Click"] = "Ctrl+ЛКМ по вкладке - |cFFFFD700окно копирования|r"

L["Enable_Chat_Copy_On_Ctrl_Click_Desc"] = "Включить копирование чата по Ctrl+ЛКМ по вкладке чата"

L["Messages"] = "Сообщения: %d"

L["Drag_to_size"] = "Перетащите для изменения размера | ПКМ для закрытия"



-- Tooltip Settings

L["Tooltip_Settings"] = "Настройки окна"

L["Enable_Tooltip_Position"] = "Изменить позицию окна"

L["Enable_Tooltip_Position_Desc"] = "Положение подсказок"

L["Tooltip_Base_Offset"] = "Базовое смещение"

L["Tooltip_Base_Offset_Desc"] = "Базовое смещение окна подсказок"

L["Tooltip_Pet_Offset"] = "Смещение для питомца"

L["Tooltip_Pet_Offset_Desc"] = "Дополнительное смещение окна подсказок для питомца"

L["Enable_Chat_Icons"] = "Показывать иконки в окне подсказок"

L["Enable_Chat_Icons_Desc"] = "Показывать иконки предметов, заклинаний и достижений в сообщениях чата"



-- Chat Appearance Settings

L["Enable_Friends_Button_Mod"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-BattleBro-Up:23:23:0:0|t Скрыть кнопку друзей"

L["Enable_Friends_Button_Mod_Desc"] = "Скрыть кнопку друзей в чате"

L["Enable_Hide_Chat_Frame_Button"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-Chat-Up:23:23:0:0|t Скрыть кнопку общения"

L["Enable_Hide_Chat_Frame_Button_Tittle"] = "Скрыть кнопку общения"

L["Enable_Hide_Chat_Frame_Button_Desc"] = "Скрыть кнопку общения в чате"

L["Enable_Hide_Chat_Scroll_Buttons"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollUp-Up:27:27:0:0|t Скрыть стрелки вверх и вниз"

L["Enable_Hide_Chat_Scroll_Buttons_Desc"] = "Скрыть стрелки прокрутки вверх и вниз в чате"

L["Enable_Hide_Chat_Bottom_Button"] = "|TInterface\\CHATFRAME\\UI-ChatIcon-ScrollEnd-Up:27:27:0:0|t Скрыть стрелку перемещения в конец"

L["Enable_Hide_Chat_Bottom_Button_Desc"] = "Скрыть стрелку перемещения в конец чата"



-- Chat Animations

L["Chat_Animations"] = "Анимации чата"

L["Enable_Chat_Animations"] = "Включить анимации чата"

L["Enable_Chat_Animations_Desc"] = "Анимация чата"

L["Chat_Tab_Show_Delay"] = "Задержка показа вкладок (сек)"

L["Chat_Tab_Show_Delay_Desc"] = "Задержка перед показом вкладок чата"

L["Chat_Tab_Hide_Delay"] = "Задержка скрытия вкладок (сек)"

L["Chat_Tab_Hide_Delay_Desc"] = "Задержка перед скрытием вкладок чата"

L["Chat_Frame_Fade_Time"] = "Длительность анимации появления чата (сек)"

L["Chat_Frame_Fade_Time_Desc"] = "Длительность анимации появления чата"

L["Chat_Frame_Fade_Out_Time"] = "Длительность анимации исчезновения чата (сек)"

L["Chat_Frame_Fade_Out_Time_Desc"] = "Длительность анимации исчезновения чата"



-- Messages

L["Profile reset to defaults."] = "Профиль сброшен на настройки по умолчанию."

L["Module enabled."] = "Модуль включён."

L["Module disabled."] = "Модуль отключён."



L["Enable_Chat_Hotkeys"] = "Включить горячие клавиши чата"

L["Hotkey_Yell"] = "|cFFFFD700Ctrl+Shift+Enter|r: Крик"

L["Hotkey_Say"] = "|cFFFFD700Shift+Enter|r: Сказать"

L["Hotkey_Auto"] = "|cFFFFD700Ctrl+Enter|r: Авто"

L["Chat_Wheel"] = "Колесо чата"

L["Enable_Chat_Bar"] = "Включить панель чата |cFFFFD700ChatBar|r"

L["Show_Chat_Bar_On_Alt"] = "Скрыть и показывать при зажатии {SUI_MODIFIER}"

L["Chat_Shortening"] = "Каналы"

L["Enable_Channel_Shortening"] = "Включить сокращения каналов"

L["Chat_Appearance"] = "Внешний вид"



-- Native extensions

L["Extensions_Title"] = "Расширения"

L["PA_Title"] = "Отслеживание перезарядок"

L["PA_Description"] = "Отслеживает способности участников группы по наблюдаемым применениям."

L["PA_General"] = "Общее"

L["PA_ShowPlayer"] = "Показывать на игроке"

L["PA_Content"] = "Показывать"

L["PA_AllAbilities"] = "Все способности"

L["PA_CooldownAbilities"] = "Только на перезарядке"

L["PA_CooldownOrActiveAbilities"] = "Только на перезарядке и в момент активности"

L["PA_Contexts"] = "Где показывать"

L["PA_Position"] = "Расположение и отображение"

L["PA_CooldownEdge"] = "Подсветка края кругового КД"

L["PA_Blizzard"] = "Стандартный внешний вид"

L["PA_Compact"] = "Компактные рамки"

L["PA_Side"] = "Сторона привязки"

L["PA_Growth"] = "Направление роста"

L["PA_Left"] = "Влево"

L["PA_Right"] = "Вправо"

L["PA_Up"] = "Вверх"

L["PA_Down"] = "Вниз"

L["PA_OffsetX"] = "Смещение X"

L["PA_OffsetY"] = "Смещение Y"

L["PA_AdaptiveTwoRows"] = "Адаптивно в две строки"
L["PA_AdaptiveTwoRowsDesc"] = "Заполняет каждый столбец сверху вниз. Нечётные иконки идут в верхний ряд, чётные — в нижний."
L["PA_Size"] = "Размер иконок"

L["PA_Spacing"] = "Отступы"

L["PA_PerRow"] = "Иконок в ряду"

L["PA_Spells"] = "Настройка заклинаний"

L["PA_AddSpell"] = "Добавить заклинание"

L["PA_ConfigureSpells"] = "Настроить заклинания"

L["PA_SpellID"] = "ID заклинания"

L["PA_Class"] = "Класс"

L["PA_Other"] = "Иное"

L["PA_Default"] = "По умолчанию"

L["PA_ResetConfirm"] = "Вернуть список заклинаний по умолчанию? Добавленные заклинания будут удалены."

L["PA_Add"] = "Добавить"

L["PA_InvalidID"] = "Неверный ID заклинания."

L["PA_SelectSpell"] = "Выбрать заклинание"

L["PA_Remove"] = "Удалить"

L["PA_SpellEnabled"] = "Отслеживать"

L["PA_Cooldown"] = "Восстановление (сек., 0 — без КД)"

L["PA_Order"] = "Порядок"

L["PA_Show"] = "Условие показа"

L["PA_IconSize"] = "Размер этой иконки"

L["PA_Text"] = "Текст восстановления"

L["PA_Glow"] = "Свечение"

L["PA_GlowType"] = "Тип свечения"

L["PA_GlowWhen"] = "Когда светиться"

L["PA_GlowColor"] = "Цвет свечения"

L["PA_GlowLines"] = "Число линий"

L["PA_GlowSpeed"] = "Скорость свечения"

L["PA_GlowLength"] = "Длина"

L["PA_GlowThickness"] = "Толщина"

L["PA_GlowOffsetX"] = "Смещение по X"

L["PA_GlowOffsetY"] = "Смещение по Y"

L["PA_GlowScale"] = "Масштаб"

L["PA_GlowBorder"] = "Граница"

L["PA_UseGlowColor"] = "Использовать свой цвет"

L["PA_WhileActive"] = "В момент активности"

L["PA_Border"] = "Рамка"

L["PA_Pixel"] = "Пиксельное"

L["PA_AutoCast"] = "Автоприменение"

L["PA_ButtonGlow"] = "Свечение кнопки"

L["PA_Always"] = "Всегда"

L["PA_OnlyCooldown"] = "На восстановлении"

L["PA_OnlyReady"] = "Готово"

L["PA_Arena"] = "Арена"

L["PA_Party"] = "Группа"

L["PA_Raid"] = "Рейд"



SarychUI.RegisterLocale("ruRU", L)

end



SarychUI.RegisterUIMap("ruRU", {

    ["ui.arena_frame_settings_aca20932"] = "Рамки арены",

    ["ui.boss_notification_message_frame_06f631c4"] = "Сообщения боссов",

    ["ui.cast_bar_f9f01465"] = "Полоса заклинаний",

    ["ui.cast_bar_type_54a6b97c"] = "Стиль полосы заклинаний",

    ["ui.cast_bars_3981d22b"] = "Полосы заклинаний",

    ["ui.combat_text_on_frames_54ab9429"] = "Текст боя на рамках",

    ["ui.frames_ce7f103c"] = "Рамки персонажей",

    ["ui.options_432b603aca"] = "Анимация чата",

    ["ui.options_4f987accd8"] = "5 |cff00ff00(включено)|r",

    ["ui.options_5e97f7923b"] = "Ауры на рамках",

    ["ui.options_622574d516"] = "Выключено",

    ["ui.options_733f10ff49"] = "Положение подсказок",

    ["ui.options_7616685b4b"] = "Серия приёмов на фокусе",

    ["ui.options_957dfa1dec"] = "Под рамкой",

    ["ui.options_a60b4b83b2"] = "Включено",

    ["ui.options_ae2c4d3893"] = "Сообщения о добыче",

    ["ui.options_c6ef888107"] = "3 |cff00ff00(включено)|r",

    ["ui.options_cf5fc9adb7"] = "Рамка игрока",

    ["ui.options_e523c10e4c"] = "Участники гильдии не в сети",

    ["ui.options_e7691c3322"] = "Индикаторы противников",

    ["ui.options_f191b65fd4"] = "2 |cff00ff00(включено)|r",

    ["ui.text_626eb562"] = "Условия привязки",

    ["ui.text_f19b13c1"] = "Рамки персонажей",

})



SarychUI.RegisterUIMap("ruRU", {

    ["Параметры недоступны в бою."] = "Параметры недоступны в бою.",

    ["Настройки недоступны в бою."] = "Настройки недоступны в бою.",

    ["Отслеживание аур ещё не инициализировано."] = "Отслеживание аур ещё не инициализировано.",

})



SarychUI.RegisterUIMap("ruRU", {

    ["Свечение при активации"] = "Свечение при активации",

    ["Длительность цикла свечения"] = "Длительность цикла свечения",

})



SarychUI.RegisterUIMap("ruRU", { ["Скрыть"] = "Скрыть" })



SarychUI.RegisterUIMap("ruRU", {

    ["ui.frame.class_icon_offsets_other"] = "Все, кроме игрока",

    ["ui.frame.class_icon_offsets_player"] = "Игрок",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.tooltip.settings"] = "Настройки тултипа",

    ["ui.tooltip.settings_desc"] = "Включает выбранный режим отображения игровых подсказок.",

    ["ui.tooltip.mode"] = "Отображение",

    ["ui.tooltip.hidden"] = "Не показывать",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.nameplates.indicator_size"] = "Размер индикаторов",

    ["ui.nameplates.change_scale"] = "Изменить масштаб",

    ["ui.nameplates.hide_elite_dragon"] = "Отключить дракона элиты",
    ["ui.nameplates.hide_level_skull"] = "Отключить уровень",
    ["ui.nameplates.hide_level_background"] = "Отключить подложку уровня",

    ["ui.nameplates.friendly_class_name_colors"] = "Цвет имени союзников по классу",

    ["ui.nameplates.friendly_preview"] = "Союзник",

    ["ui.nameplates.mode_reload_hint"] = "|cFFFFD700Внимание:|r После изменения потребуется перезагрузка интерфейса.",

    ["ui.text_b3e68b98"] = "Количество на персонажах",

    ["ui.text_0781c0a5"] = "Включить состояние количества",

    ["ui.options.saved"] = "Сохранено",

    ["ui.options_09ba471fba"] = "Эмоции",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.chat.data_bar"] = "Информационная панель",

    ["ui.chat.data_bar.enabled"] = "Включить информационную панель",

    ["ui.chat.data_bar.alt_enabled"] = "Дополнительно при {SUI_MODIFIER}",

    ["ui.chat.data_bar.alt_desc"] = "Пока активен режим {SUI_MODIFIER}, показывает выбранный дополнительный показатель. После отпускания возвращает основной. Настройки текста и подсказки общие для этой области.",

    ["ui.chat.data_bar.alt_content"] = "Показатель при {SUI_MODIFIER}",

    ["ui.chat.data_bar.alt_same"] = "Основной показатель",

    ["ui.chat.data_bar.tooltip_appearance"] = "Оформление подсказок",

    ["ui.chat.data_bar.tooltip_style"] = "Стиль подсказки",

    ["ui.chat.data_bar.tooltip_style_classic"] = "Стандартный внешний вид",

    ["ui.chat.data_bar.content"] = "Показатель",

    ["ui.chat.data_bar.text"] = "Показывать текст",

    ["ui.chat.data_bar.text_desc"] = "Показывать подпись перед значением. При отключении остаётся само значение.",

    ["ui.chat.data_bar.tooltip"] = "Показывать подсказку",

    ["ui.chat.data_bar.left"] = "Слева",

    ["ui.chat.data_bar.middle"] = "По центру",

    ["ui.chat.data_bar.right"] = "Справа",

    ["ui.chat.always_show"] = "Показывать всегда",
    ["ui.chat.always_class_color"] = "Отображать всегда цвет класса",
    ["ui.chat.always_class_color_note"] = "Пока настройка включена, имена игроков во всех вкладках и каналах чата окрашиваются по классу. Отключить цвет для отдельной вкладки или канала нельзя.",
    ["ui.chat.always_class_color_desc"] = "Включает цвет класса для авторов сообщений во всех каналах, включая новые. При выключении снимает все эти галочки, после чего их можно настроить вручную.",
    ["ui.chat.in_chat"] = "В чате",

    ["ui.chat.data_bar.desc"] = "Три настраиваемых показателя под окном чата.",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.action_bars.micro_and_bags"] = "Микроменю и сумки",

    ["ui.action_bars.page_numbers"] = "Номера страниц",

    ["ui.action_bars.position_scale"] = "Позиция и масштаб",

    ["ui.action_bars.keyring"] = "Связка ключей",

    ["ui.action_bars.change_scale"] = "Изменить масштаб",

    ["ui.action_bars.central_multilevel"] = "Центральные многоуровневые",

    ["ui.action_bars.buttons"] = "Кнопки",

    ["ui.action_bars.macro_names"] = "Названия макросов",

    ["ui.action_bars.equipment_set_names"] = "Названия комплектов",

    ["ui.action_bars.hide_equipment_set_names"] = "Скрыть названия комплектов",

    ["ui.action_bars.equipment_set_sample"] = "Рейд",

    ["ui.action_bars.move_stack"] = "Переместить всю группу панелей",

    ["ui.action_bars.detach"] = "Отсоединить",

    ["ui.action_bars.attached_to"] = "присоединена к: %s",

    ["ui.action_bars.attached_here_one"] = "к ней присоединена: %s",

    ["ui.action_bars.attached_here_many"] = "к ней присоединены: %s",

    ["ui.action_bars.blizzard_interface"] = "Стандартный интерфейс Blizzard",

    ["ui.action_bars.page_switching"] = "Переключение страниц",

    ["ui.action_bars.frame_counter"] = "Счётчик кадров",

    ["ui.action_bars.page_buttons"] = "Кнопки переключения страниц",

    ["ui.action_bars.micro_settings"] = "Настройки кнопок микроменю",

    ["ui.action_bars.bags_settings"] = "Настройки сумок",

    ["ui.action_bars.backpack_only"] = "Оставить только рюкзак",

    ["ui.action_bars.backpack_scale_enabled"] = "Изменить масштаб рюкзака",

    ["ui.action_bars.backpack_only_desc"] = "Скрывает кнопки четырёх сумок и связки ключей, оставляя только кнопку рюкзака. Сами сумки остаются доступны.",

    ["ui.action_bars.change_position"] = "Изменить расположение",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.until_doors_open_8746f383"] = "Время до открытия дверей",
    ["ui.arena.reduce_spam"] = "Сократить спам на арене",
    ["ui.cc.arena_countdown_offset"] = "Смещение отсчёта (сек.)",

    ["ui.cc.arena_countdown_offset_desc"] = "Сдвиг окончания отсчёта от −5 до +5 секунд. Отрицательное значение — раньше, положительное — позже. 0 — без поправки. Шаг 0.001 секунды (1 мс); точное значение можно ввести в поле.",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.gearscore.display_mode"] = "Показывать",

    ["ui.gearscore.thousands_separator"] = "Разделитель тысяч",

    ["ui.gearscore.thousands_separator_desc"] = "Разделять тысячи запятой в значениях GearScore: 6831 → 6,831. Действует в окне персонажа, осмотре и подсказках.",

    ["ui.gearscore.display_mode_desc"] = "Выбор действует в окне персонажа, осмотре и подсказках. Item Level — среднее по 17 слотам надетой экипировки, включая дальнобойное оружие или реликвию, без рубашки и гербовой накидки. Пустой слот считается за 0, двуручное оружие без предмета во второй руке — за оба оружейных слота. Цвет среднего значения сохраняется по GearScore. Для подсказок вещей включается штатная настройка WoW «Уровни предметов», без дополнительной строки; при отключении аддона эта настройка сохраняется.",

    ["ui.gearscore.item_level"] = "Item Level (средний уровень предметов)",

    ["ui.gearscore.unit_tooltip"] = "Показывать в подсказке персонажа",

    ["ui.gearscore.inspect"] = "Показывать в окне осмотра",

    ["ui.gearscore.item_tooltip"] = "Показывать в подсказке предмета",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.options_03ced8ccad"] = "Стандартный внешний вид",

    ["ui.options_0c9679e136"] = "Стандартный внешний вид",

    ["ui.options_197d675c99"] = "Стандартный внешний вид",

    ["ui.options_97669bb5d5"] = "Стандартный внешний вид",

    ["ui.options_cfdb8b654b"] = "Стандартный внешний вид",

    ["ui.options_b7a531d730"] = "Стандартный интерфейс Blizzard (BFA)",



    ["ui.equipment.title"] = "Информация о экипировке",

    ["ui.equipment.score"] = "Отображать GearScore / Item Level",

    ["ui.equipment.sources"] = "Показывать источники экипировки",

    ["ui.equipment.sources_title"] = "Источники экипировки",

    ["ui.equipment.very_rare"] = "Особо редкий предмет",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.tooltip.control_title"] = "Управление подсказкой",

    ["ui.tooltip.id_title"] = "ID в подсказках",

    ["ui.tooltip.show_ids"] = "Показывать ID",

    ["ui.tooltip.position_title"] = "Изменить расположение подсказки",

    ["ui.tooltip.position_desc"] = "Смещение стандартной подсказки относительно правого нижнего угла. При нулевых X/Y сохраняется штатное положение. Подсказки у курсора и возле предметов не перемещаются.",

    ["ui.tooltip.ownership_title"] = "Информация о количествах у персонажей",

    ["ui.text_b7abef91"] = "Ход каста поверх иконки",

    ["ui.text_00375055"] = "Показывать круговой индикатор времени каста поверх иконки заклинания.",

    ["ui.text_ce053e70"] = "Показывать иконку текущего заклинания слева от кастбара игрока.",

    ["ui.castbar.player_icon_group"] = "Иконка заклинания игрока",

    ["ui.castbar.latency_title"] = "Задержка заклинания",

    ["ui.castbar.latency_enable"] = "Показывать зону задержки",

    ["ui.castbar.latency_desc"] = "Красная зона на полосе игрока показывает задержку от отправки заклинания до подтверждения начала каста. Для поддерживаемых заклинаний зона находится слева. Размер ограничен полосой.",

    ["ui.castbar.latency_text"] = "Показывать задержку в миллисекундах",

    ["ui.castbar.latency_text_position"] = "Расположение текста",

    ["ui.castbar.latency_above"] = "Над полосой",

    ["ui.castbar.latency_below"] = "Под полосой",

    ["ui.castbar.latency_text_alpha"] = "Прозрачность текста",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.action_bars.show_panel_on_modifier_desc"] = "Мгновенно показывать панель при зажатой клавише {SUI_MODIFIER}. После отпускания сразу возвращать её обычную прозрачность, если курсор не находится над панелью. Время анимации применяется только к наведению.",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.bindings.title"] = "Назначение клавиш",

    ["ui.bindings.native_launcher"] = "Удобное назначение",

    ["ui.bindings.help"] = "Наведите курсор на кнопку панели и нажмите клавишу или кнопку мыши.",

    ["ui.bindings.dialog_help"] = "Наведите курсор на кнопку панели и %sнажмите клавишу|r или %sкнопку мыши|r.",

    ["ui.bindings.clear_help"] = "%s - удалить привязки выбранной кнопки.",

    ["ui.bindings.character"] = "Только для этого персонажа",

    ["ui.bindings.unbound"] = "Клавиши не назначены",

    ["ui.bindings.hover_help"] = "Нажмите клавишу для назначения. Escape - удалить привязки.",

    ["ui.bindings.reassigned"] = "%s: заменена привязка «%s».",

    ["ui.bindings.failed"] = "Не удалось назначить клавишу. Прежние привязки восстановлены.",

    ["ui.bindings.action_button"] = "Панель %d, кнопка %d",

    ["ui.created_bars.tab"] = "Создать",

    ["ui.created_bars.title"] = "Дополнительные панели",

    ["ui.created_bars.new"] = "Создать панель",

    ["ui.created_bars.panel"] = "Панель %d",

    ["ui.created_bars.help"] = "Создайте панель и перетащите в неё способности, предметы или макросы. Панели сохраняются при любом типе основных панелей. При перемещении их можно пристыковать над или под любой кнопкой другой панели.",

    ["ui.created_bars.slots"] = "Количество кнопок",

    ["ui.created_bars.docked"] = "Панель пристыкована: расстояние и масштаб берутся у соседней панели.",

    ["ui.created_bars.appearance_source"] = "Масштаб и расстояние между кнопками — из «%s». Видимость настраивается отдельно у этой панели.",

    ["ui.created_bars.undock"] = "Отсоединить панель",

    ["ui.created_bars.delete"] = "Удалить панель",

    ["ui.created_bars.delete_confirm"] = "Удалить эту панель и её содержимое?",

})



-- Native settings/previews use T(), whose stable keys resolve through UIMaps.

SarychUI.RegisterUIMap("ruRU", {

    ["ui.options_759983dd1e"] = "Для применения некоторых быстрых настроек может потребоваться перезагрузка интерфейса. Для настроек графики требуется полный перезапуск игры. |TInterface\\TutorialFrame\\UI-TutorialFrame-QuestCursor:36:36:0:0|t",

    ["ui.info_target.name"] = "Сарыч",

    ["ui.info_target.caption"] = "Сарыч - редкий NPC, ID 462. Западный Край.",

    ["ui.info_target.story"] = "Тысячи игроков проходили через Западный Край, даже не подозревая о его существовании. Кто-то встретил его случайно, а кто-то не встретит никогда. Но всё это не отменяет одного любопытного факта:",

    ["ui.info_target.conclusion"] = "из всех обитателей Азерота Сарыч ближе всего именно к людям.",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.unit_frames.thousands_suffix"] = "Обозначение тысяч",
    ["ui.unit_frames.decimal_separator"] = "Десятичный разделитель",
    ["ui.unit_frames.decimal_dot"] = "Точка (36.3)",
    ["ui.unit_frames.decimal_comma"] = "Запятая (36,3)",
    ["ui.unit_frames.short_values"] = "Сокращённые значения",
    ["ui.unit_frames.display_conditions"] = "Условия отображения",

    ["ui.unit_frames.change_text_size"] = "Изменить размер текста",

    ["ui.unit_frames.disable_rest_state"] = "Отключить режим отдыха",

    ["ui.unit_frames.disable_leader_icon"] = "Отключить иконку лидера",

    ["ui.unit_frames.change_name_background"] = "Изменить фон имени",

    ["ui.unit_frames.change_pet_names"] = "Изменить имена питомцев",

    ["ui.unit_frames.pvp"] = "PvP",

})



-- Shared labels for unit frames, minimap, world map and action bars.

SarychUI.RegisterUIMap("ruRU", {

    ["ui.unit_frames.indicator_type"] = "Тип индикатора",

    ["ui.unit_frames.blizzard_settings_note"] = "Стандартные настройки интерфейса Blizzard",

    ["ui.text_c7e65b14"] = "Скрыть флажок сложности подземелья/рейда",

    ["ui.10_25_33cc4988"] = "Скрыть стандартный флажок, показывающий размер группы (10/25) и обычный или героический режим.",

    ["ui.general_b250a3d6"] = "Общее",

    ["ui.text_0d7f9c9f"] = "Текстуры",

    ["ui.text_3935620d"] = "Скрыть текстуры поверх полосы опыта",

    ["ui.text_eb95753f"] = "Скрыть текстуры поверх полосы репутации",

    ["ui.text_87af228b"] = "Скрыть маркер бодрости",

    ["ui.action_bars.side_panels"] = "Панели 3 и 4 (боковые панели)",

    ["ui.action_bars.change_y"] = "Изменить положение по Y",

    ["ui.action_bars.bag_contents"] = "Состав панели",

    ["ui.action_bars.appearance_type"] = "Тип внешнего вида",

    ["ui.micro_menu_0fc8f435"] = "Микроменю",

    ["ui.options_8f8f9fd6cf"] = "Скрыть названия макросов",

    ["ui.action_bars.scale_visibility"] = "Масштаб и видимость",

    ["ui.action_bars.rows"] = "Количество строк",

    ["ui.text_d6f132e5"] = "Направление роста",

    ["ui.action_bars.grow_x"] = "Рост по горизонтали",

    ["ui.action_bars.grow_y"] = "Рост по вертикали",

    ["ui.action_bars.button_spacing"] = "Расстояние между кнопками",

    ["ui.options_85d9486df1"] = "Вправо",

    ["ui.options_b52750122c"] = "Влево",

    ["ui.options_7e3eb48e2c"] = "Вниз",

    ["ui.options_7032fca89d"] = "Вверх",

    ["ui.map.allies"] = "Группа и рейд",

    ["ui.map.ally_style"] = "Отображение союзников",

    ["ui.map.ally_blizzard"] = "Стандартный интерфейс Blizzard",

    ["ui.map.ally_class"] = "Цвет класса",

    ["ui.map.ally_combat_flash"] = "Индикация боя",

    ["ui.map.ally_combat_flash_desc"] = "Подсвечивать красным отметки союзников, находящихся в бою. При отключении точки постоянно сохраняют цвет класса.",

    ["ui.action_bars.native_settings"] = "Панели команд",

    ["ui.action_bars.bottom_left"] = "Нижняя левая панель",

    ["ui.action_bars.bottom_right"] = "Нижняя правая панель",

    ["ui.action_bars.right"] = "Правая панель",

    ["ui.action_bars.right_two"] = "Правая панель 2",

    ["ui.action_bars.lock"] = "Закрепить панели команд",

    ["ui.action_bars.always_show"] = "Отображать всегда",

    ["ui.action_bars.secure_toggle"] = "Блок случайного выключения",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.attack.module"] = "Полосы заклинаний и атак",

    ["ui.attack.description"] = "Полосы заклинаний, таймеры атак оружием и глобальной перезарядки.",

    ["ui.attack.swing"] = "Таймер атак",

    ["ui.cc.gcd_timer"] = "Отображать таймер GCD",
    ["ui.cc.gcd_edge"] = "Золотистый край GCD",
    ["ui.cc.gcd_edge_desc"] = "Показывать золотистый луч кругового GCD на панелях действий, питомца и стоек.",
    ["ui.cc.aura_text_hint"] = "Если на аурах цели или фокуса нет текста таймера, уменьшите минимальный масштаб и размер иконки в блоке «Условия отображения».",
    ["ui.cc.gcd_bar_display"] = "Отображение полосы",
    ["ui.attack.gcd"] = "Полоса GCD",

    ["ui.attack.gcd_style"] = "Полоса глобальной перезарядки над полосой игрока. Всегда используется стиль Dragonflight.",

    ["ui.attack.mainhand"] = "Основная рука",

    ["ui.attack.offhand"] = "Вторая рука",

    ["ui.attack.ranged"] = "Дальний бой",

    ["ui.attack.twohand"] = "Двуручное оружие",

    ["ui.attack.hand_note"] = "Основная рука учитывает одноручное и двуручное оружие. Вторая рука и дальний бой отображаются при наличии подходящего оружия.",

    ["ui.attack.height"] = "Высота",

    ["ui.attack.width"] = "Ширина",

    ["ui.attack.relative_width"] = "Ширина относительно полосы заклинаний",

    ["ui.attack.opacity"] = "Непрозрачность",

    ["ui.attack.text"] = "Показывать название и время",

    ["ui.attack.move"] = "Свободное перемещение",

    ["ui.attack.reset_position"] = "Сбросить положение",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.attack.weapon_icon"] = "Показывать иконку оружия",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.options_ec1868c5a7"] = "Тест",

    ["ui.test.start"] = "Включить тест",

    ["ui.test.stop"] = "Остановить тест",

    ["ui.options_2aa205e3d3"] = "Тест |cff00ff00(вкл)|r",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.attack.style.bars"] = "Dragonflight полосы",

    ["ui.attack.style.timer"] = "Таймер",

    ["ui.attack.style.icon"] = "Иконка",
    ["ui.frame.combat_timer"] = "Отображать таймер",
    ["ui.frame.combat_inside"] = "Внутри иконки",
    ["ui.frame.pseudo_title"] = "Псевдокомбат",
    ["ui.frame.pseudo_HUNTER"] = "Питомцы %sохотника%s",
    ["ui.frame.pseudo_WARLOCK"] = "Демоны %sчернокнижника%s",
    ["ui.frame.pseudo_DEATHKNIGHT"] = "Вурдалак %sрыцаря смерти%s",
    ["ui.frame.pseudo_MAGE"] = "Элементаль воды %sмага%s",
    ["ui.frame.pseudo_SHAMAN"] = "Волки %sшамана%s",
    ["ui.frame.pseudo_casting"] = "Учитывать каст питомца без видимой цели",
    ["ui.frame.pseudo_hint"] = "Только на арене. Если питомец нацелился на вас или союзника, «Ошеломление» может не сработать на его хозяина даже вне боя. Полупрозрачная иконка предупреждает о такой возможности.",
    ["ui.frame.combat_icon_settings"] = "Настройки иконки",
    ["ui.frame.combat_timer_settings"] = "Настройки таймера",
    ["ui.frame.combat_timer_hint"] = "Примерное время до выхода из боя. Последние 3 секунды цифры мигают. В стиле «Иконка» вместе с ними мигает иконка и продолжает мигать после нуля. В стиле Blizzard у неё своя анимация.",

    ["ui.attack.icon_text_color"] = "Цвет текста на иконке",

    ["ui.attack.hide_icon_text"] = "Скрыть текст на иконке",

    ["ui.attack.icon_and_text"] = "Иконка и текст",

    ["ui.attack.icon_text_size"] = "Размер текста на иконке",

    ["ui.attack.icon_size"] = "Размер иконки",

    ["ui.attack.time_position"] = "Положение времени",

    ["ui.attack.position.top"] = "Сверху",

    ["ui.attack.position.bottom"] = "Снизу",

    ["ui.attack.position.left"] = "Слева",

    ["ui.attack.position.right"] = "Справа",

    ["ui.attack.show_name"] = "Показывать название",

    ["ui.attack.show_time"] = "Показывать время",

    ["ui.attack.text_position"] = "Положение текста",

    ["ui.attack.bar_to_move"] = "Полоса для перемещения",

    ["ui.attack.position.inside_left"] = "Внутри слева",

    ["ui.attack.position.inside_center"] = "Внутри по центру",

    ["ui.attack.position.inside_right"] = "Внутри справа",

    ["ui.attack.position.above_left"] = "Над полосой слева",

    ["ui.attack.position.above_center"] = "Над полосой по центру",

    ["ui.attack.position.above_right"] = "Над полосой справа",

    ["ui.attack.position.below_left"] = "Под полосой слева",

    ["ui.attack.position.below_center"] = "Под полосой по центру",

    ["ui.attack.position.below_right"] = "Под полосой справа",

    ["ui.attack.position.outside_left"] = "Снаружи слева",

    ["ui.attack.position.outside_right"] = "Снаружи справа",

    ["ui.floating_text.incoming"] = "Входящий урон и лечение",

    ["ui.floating_text.healing"] = "Входящее лечение",

    ["ui.floating_text.damage"] = "Входящий урон",

    ["ui.floating_text.procs"] = "Текст срабатываний",



    ["ui.floating_text.extra_frame"] = "Дополнительный фрейм",

    ["ui.floating_text.alerts"] = "Оповещения",



    ["ui.floating_text.other_messages"] = "Иные сообщения",



})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.floating_text.combat_events"] = "Рассеивания и кража",

    ["ui.floating_text.offensive"] = "Рассеивание и кража с противников",

    ["ui.floating_text.defensive"] = "Рассеивание с союзников",

    ["ui.floating_text.on_player"] = "Эффекты, снятые с меня",

    ["ui.floating_text.sample_effect"] = "Слово силы: Щит",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.floating_text.failures"] = "Неудачные рассеивания",

    ["ui.floating_text.interrupts"] = "Прерывания заклинаний",

    ["ui.floating_text.interrupted"] = "Прервано",

    ["ui.floating_text.sample_cast"] = "Огненный шар",

    ["ui.floating_text.result_failed"] = "Неудача",

    ["ui.floating_text.result_miss"] = "Промах",

    ["ui.floating_text.result_resist"] = "Сопротивление",

    ["ui.floating_text.result_absorb"] = "Поглощение",

    ["ui.floating_text.result_immune"] = "Невосприимчивость",

    ["ui.floating_text.result_reflect"] = "Отражение",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.action_bars.text"] = "Текст",

    ["ui.action_bars.text_settings"] = "Настройка текста биндов и макросов",

    ["ui.action_bars.hotkey_text"] = "Горячие клавиши (бинды)",

    ["ui.action_bars.macro_text"] = "Названия макросов",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.interface_style.dark"] = "Тёмный стиль",

    ["ui.interface_style.nameplate_border_color"] = "Цвет рамки индикатора здоровья",
    ["ui.interface_style.nameplate_aura_borders"] = "Рамки на аурах",

    ["ui.interface_style.world_font_restart"] = "Текст интерфейса меняется сразу. Для изменения или восстановления шрифта цифр урона и имён над существами полностью закройте и заново запустите игру. Одного /reload недостаточно.",

    ["ui.chat.data_bar.font"] = "Шрифт информационной панели",

    ["ui.chat.change_font"] = "Изменить шрифт",

    ["ui.chat.change_buttons"] = "Изменить кнопки",

    ["ui.chat.copy_shortcut_note"] = "Ctrl + ЛКМ по вкладке |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:80:225:306|t",

    ["ui.chat.tabs_and_input"] = "Вкладки и строка ввода",

    ["ui.chat.shorten_mode"] = "Режим сокращения",
    ["ui.chat.shorten_auto"] = "Автоматически",
    ["ui.chat.square_brackets"] = "Включить квадратные скобки",
    ["ui.chat.shorten_auto_help"] = "Автоматический формат — 4. Алекс или [4] [Алекс]. Для гильдии и группы используются [G] и [P]. Ручные сокращения сохраняются.",
    ["ui.chat.history_title"] = "История сообщений",
    ["ui.chat.history_count"] = "Количество сообщений",
    ["ui.chat.history_help"] = "Можно увеличить стандартный лимит истории чата со 128 до 2500 сообщений.",
    ["ui.chat.ctrl_scroll_edge"] = "|cffffffffВключить |r|cFFFFD700Ctrl|r|cffffffff для быстрого перемещения в начало или конец чата|r",
    ["ui.chat.scroll_shortcut_note"] = "при зажатом Shift |TInterface\\TUTORIALFRAME\\UI-TUTORIAL-FRAME:22:22:0:0:512:512:8:72:428:492|t",

    ["ui.interface_style.system_font"] = "Изменить шрифт всей системы",

    ["ui.interface_style.bar_textures"] = "Изменить текстуры полос",

    ["ui.interface_style.smooth"] = "Плавный градиент",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.quick_settings.click_deselect"] = "Снимать цель кликом по пустому месту",

})

SarychUI.RegisterUIMap("ruRU", {

    ["ui.transfer_profiles.save"] = "Сохранить персонажа",

    ["ui.transfer_profiles.title"] = "Сохранённые профили панелей",

    ["ui.transfer_profiles.help"] = "Сохранение обновляет активный спек этого персонажа. Для второго переключите спек и сохраните ещё раз. Профили доступны всем персонажам аккаунта.",

    ["ui.transfer_profiles.empty"] = "Профилей пока нет. Нажмите «Сохранить профиль» выше.",

    ["ui.transfer_profiles.saved"] = "Сохранён профиль %s: специализация %d.",

    ["ui.transfer_profiles.spec"] = "Специализация %d",

    ["ui.transfer_profiles.what"] = "Что применить",

    ["ui.transfer_profiles.macros"] = "Макросы",

    ["ui.transfer_profiles.bindings"] = "Назначение клавиш",

    ["ui.transfer_profiles.actions"] = "Содержимое панелей команд",

    ["ui.transfer_profiles.apply"] = "Применить",

    ["ui.transfer_profiles.delete"] = "Удалить",

    ["ui.transfer_profiles.delete_confirm"] = "Удалить сохранённый профиль %s и обе его специализации?",

    ["ui.transfer_profiles.target"] = "Применить к текущей специализации %d. Таланты не меняются.",

    ["ui.transfer_profiles.other_class"] = "Панели и таланты другого класса применить нельзя.",

    ["ui.transfer_profiles.combat"] = "Сохранение и применение профиля панелей недоступны в бою.",

    ["ui.transfer_profiles.vehicle"] = "Выйдите из транспорта или режима управления, затем сохраните профиль.",

    ["ui.transfer_profiles.unavailable"] = "Хранилище профилей панелей недоступно.",

    ["ui.transfer_profiles.missing_spec"] = "Эта специализация ещё не сохранена.",

    ["ui.transfer_profiles.invalid"] = "Не удалось прочитать сохранение: данные повреждены или версия не поддерживается.",

    ["ui.transfer_profiles.spec_changed"] = "Специализация изменилась. Откройте сохранённый профиль заново.",

    ["ui.transfer_profiles.select_category"] = "Выберите, что применить.",

    ["ui.transfer_profiles.macros_help"] = "Восстановить макросы аккаунта и персонажа. Если места не хватит, перед заменой появится подтверждение.",

    ["ui.transfer_profiles.bindings_help"] = "Заменить назначения клавиш этого персонажа сохранёнными.",

    ["ui.transfer_profiles.actions_help"] = "Восстановить способности, предметы и макросы в 120 штатных ячейках текущего спека. Неизвестные способности будут пропущены, соответствующие ячейки очищены. Нужные панелям макросы создаются или обновляются даже без галочки «Макросы». Оформление и расположение панелей не меняются.",

})

SarychUI.RegisterUIMap("ruRU", {

    ["ui.transfer_profiles.talents"] = "Таланты",

    ["ui.transfer_profiles.talents_unavailable"] = "Модуль талантов ещё не готов.",

    ["ui.transfer_profiles.talents_missing"] = "В этом сохранении нет талантов. Сохраните персонажа ещё раз.",

    ["ui.transfer_profiles.talents_busy"] = "Дождитесь завершения применения талантов.",

    ["ui.transfer_profiles.talents_reset"] = "Для этой ветки сначала сбросьте текущие таланты у тренера. Остальные настройки не применены.",

    ["ui.transfer_profiles.talents_points"] = "Недостаточно свободных очков талантов. Остальные настройки не применены.",

    ["ui.transfer_profiles.talents_failed"] = "Не удалось подтвердить применение талантов. Проверьте ветку и повторите применение.",

})





SarychUI.RegisterUIMap("ruRU", {

    ["ui.nameplate_api.integration"] = "API неймплейтов",

    ["ui.nameplate_api.description"] = "Использует готовый Sarych API или AwesomeWotlk для юнитов и аур. Без них сохраняется поддержка стандартного клиента.",

    ["ui.nameplate_api.range_set"] = "API неймплейтов включён; nameplateDistance установлен в 42.",

    ["ui.nameplate_api.range_unavailable"] = "API неймплейтов включён. Его необязательный CVar nameplateDistance недоступен.",

    ["ui.nameplate_api.not_detected"] = "|cffff4444Готовый Sarych API или AwesomeWotlk не обнаружен.|r",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.nameplate_api.connected"] = "|cff00ff00Подключён: %s|r",

    ["ui.nameplate_api.available_disabled"] = "|cffffcc00Доступен: %s. Интеграция выключена.|r",

    ["ui.nameplate_api.control_hint"] = "Для Warcraft Lab Control: включите Awesome. Остальные модули можно выбирать независимо; затем перезапустите игру.",

})



-- Flexible nameplate settings and portrait resolution (2026-11-28).

SarychUI.RegisterUIMap("ruRU", {

    ["ui.nameplates.flexible.title"] = "Расширенные настройки",

    ["ui.nameplates.flexible.placement"] = "Размещение",

    ["ui.nameplates.flexible.stacking"] = "Наслоение",

    ["ui.nameplates.flexible.movement"] = "Движение",

    ["ui.nameplates.flexible.visibility"] = "Видимость",

    ["ui.nameplates.flexible.clamping"] = "Края экрана",

    ["ui.nameplates.flexible.mouse"] = "Наведение и нажатия",

    ["ui.nameplates.flexible.reset_section"] = "Сбросить раздел",

    ["ui.nameplates.flexible.unavailable"] = "Некоторые настройки недоступны в установленном расширении возможностей.",

    ["ui.nameplates.flexible.distance"] = "Дистанция отображения",

    ["ui.nameplates.flexible.placement_offset"] = "Вертикальное смещение",

    ["ui.nameplates.flexible.stacking_mode"] = "Режим наложения",

    ["ui.nameplates.flexible.spacing_x"] = "Горизонтальный интервал",

    ["ui.nameplates.flexible.spacing_y"] = "Вертикальный интервал",

    ["ui.nameplates.flexible.raise_distance"] = "Максимальный подъём",

    ["ui.nameplates.flexible.pull_distance"] = "Максимальное стягивание",

    ["ui.nameplates.flexible.hysteresis"] = "Скорость разделения пар",

    ["ui.nameplates.flexible.raise_speed"] = "Скорость подъёма",

    ["ui.nameplates.flexible.lower_speed"] = "Скорость опускания",

    ["ui.nameplates.flexible.pull_speed"] = "Скорость стягивания",

    ["ui.nameplates.flexible.inertia"] = "Отзывчивость движения",

    ["ui.nameplates.flexible.occlusion_mode"] = "Препятствия влияют на видимость",

    ["ui.nameplates.flexible.occlusion_alpha"] = "Непрозрачность за препятствиями",

    ["ui.nameplates.flexible.non_target_alpha"] = "Непрозрачность остальных целей",

    ["ui.nameplates.flexible.alpha_speed"] = "Скорость изменения непрозрачности",

    ["ui.nameplates.flexible.clamp_mode"] = "Удержание в пределах экрана",

    ["ui.nameplates.flexible.clamp_vertical"] = "Отступ от верхнего и нижнего края",

    ["ui.nameplates.flexible.clamp_horizontal"] = "Отступ от боковых краёв",

    ["ui.nameplates.flexible.mouse_mode"] = "Режим наведения",

    ["ui.nameplates.flexible.hitbox_anchor"] = "Привязка области нажатия",

    ["ui.nameplates.flexible.enemy_height"] = "Высота области нажатия врагов",

    ["ui.nameplates.flexible.enemy_width"] = "Ширина области нажатия врагов",

    ["ui.nameplates.flexible.friendly_height"] = "Высота области нажатия союзников",

    ["ui.nameplates.flexible.friendly_width"] = "Ширина области нажатия союзников",

    ["ui.nameplates.flexible.overlap"] = "Перекрытие",

    ["ui.nameplates.flexible.stack_all"] = "Наслоение: все",

    ["ui.nameplates.flexible.stack_enemies"] = "Наслоение: враги",

    ["ui.nameplates.flexible.stack_friends"] = "Наслоение: союзники",

    ["ui.nameplates.flexible.smart_all"] = "Умное наслоение: все",

    ["ui.nameplates.flexible.smart_enemies"] = "Умное наслоение: враги",

    ["ui.nameplates.flexible.smart_friends"] = "Умное наслоение: союзники",

    ["ui.nameplates.flexible.mouse_default"] = "Обычное поведение",

    ["ui.nameplates.flexible.mouse_enemy_through"] = "Нажатия сквозь врагов",

    ["ui.nameplates.flexible.mouse_enemy_through_raise"] = "Сквозь врагов, союзники поверх",

    ["ui.nameplates.flexible.mouse_enemy_through_combat"] = "Сквозь врагов, союзники поверх в бою",

    ["ui.nameplates.flexible.mouse_friendly_through"] = "Нажатия сквозь союзников",

    ["ui.nameplates.flexible.mouse_friendly_through_raise"] = "Сквозь союзников, враги поверх",

    ["ui.nameplates.flexible.mouse_friendly_through_combat"] = "Сквозь союзников, враги поверх в бою",

    ["ui.nameplates.flexible.mouse_raise"] = "Под курсором — поверх остальных",

    ["ui.nameplates.flexible.mouse_raise_combat"] = "Под курсором — поверх остальных в бою",

    ["ui.nameplates.flexible.disabled"] = "Выключено",

    ["ui.nameplates.flexible.clamp_all"] = "Все индикаторы, только сверху",

    ["ui.nameplates.flexible.clamp_bosses"] = "Боссы, только сверху",

    ["ui.nameplates.flexible.clamp_all_edges"] = "Все индикаторы, со всех сторон",

    ["ui.nameplates.flexible.clamp_bosses_edges"] = "Боссы, со всех сторон",

    ["ui.nameplates.flexible.top"] = "Сверху",

    ["ui.nameplates.flexible.center"] = "По центру",

    ["ui.nameplates.flexible.bottom"] = "Снизу",

    ["ui.nameplates.flexible.always"] = "Всегда",

    ["ui.nameplates.flexible.out_of_combat"] = "Только вне боя",

    ["ui.nameplates.flexible.placement_help"] = "Вертикальное смещение задаёт положение индикатора относительно его обычной точки привязки.",

    ["ui.nameplates.flexible.stacking_help"] = "Наслоение раздвигает перекрывающиеся индикаторы. Умное наслоение допускает более плотное размещение, если снизу хватает места, поэтому индикаторы могут чаще менять порядок.",

    ["ui.nameplates.flexible.hysteresis_help"] = "Скорость разделения пар: большое значение быстрее освобождает индикаторы после расхождения, маленькое дольше сохраняет их взаимное положение.",

    ["ui.nameplates.flexible.inertia_help"] = "Большая отзывчивость ускоряет реакцию индикаторов на перемещение. Маленькая делает движение более плавным и тяжёлым.",

    ["ui.nameplates.flexible.occlusion_help"] = "Препятствия — стены и ландшафт. Положительное значение непрозрачности умножает непрозрачность остальных целей; отрицательное задаёт её верхний предел по модулю числа.",

    ["ui.nameplates.flexible.alpha_help"] = "Скорость изменения непрозрачности: 1 — мгновенное переключение.",

    ["ui.nameplates.flexible.mouse_help"] = "Поднятие выводит индикатор под курсором поверх других. Текущая цель сохраняет приоритет. Нажатия сквозь индикаторы позволяют выбирать объекты за ними.",

    ["ui.nameplates.flexible.anchor_help"] = "Привязка определяет, откуда отсчитывается высота области нажатия. Выберите её в соответствии с расположением полосы здоровья.",

    ["ui.unit_frames.portrait_resolution"] = "Изменить разрешение портрета",

    ["ui.unit_frames.portrait_resolution_size"] = "Размер текстуры",

    ["ui.unit_frames.portrait_resolution_enabled_desc"] = "Повышает разрешение текстур портретов. При включении устанавливается 128 x 128, при выключении — стандартные 64 x 64.",

    ["ui.native.extension_unavailable"] = "Расширение возможностей для этой настройки недоступно.",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.system.extended.title"] = "Расширенный режим работы",

    ["ui.system.extended.active"] = "Активен расширенный режим работы",

    ["ui.system.extended.standard"] = "Активен стандартный режим работы",

    ["ui.system.extended.active_help"] = "Используются дополнительные возможности игрового клиента.",

    ["ui.system.extended.available_help"] = "Модификация клиента обнаружена. Расширенный режим доступен для активации.",

    ["ui.system.extended.unavailable_help"] = "Для использования расширенного режима необходима дополнительная модификация клиента.",

    ["ui.system.extended.reload"] = "После изменения потребуется перезагрузка интерфейса.",

    ["ui.system.extended.description"] = "Расширенный режим работы: дополнительные возможности клиента, Sarych API, AwesomeWotlk, API неймплейтов.",

})



SarychUI.RegisterUIMap("ruRU", { ["ui.system.extended.performance"] = "Максимальная производительность" })





SarychUI.RegisterUIMap("ruRU", { ["ui.common.go_to"] = "Перейти" })





SarychUI.RegisterUIMap("ruRU", { ["ui.system.extended.required_for"] = "Для «%s» требуется включённый расширенный режим работы." })



SarychUI.RegisterUIMap("ruRU", { ["ui.common.reset"] = "Сбросить" })

SarychUI.RegisterUIMap("ruRU", { ["ui.nameplates.flexible.reset_confirm"] = "Сбросить настройки раздела «%s» к значениям по умолчанию?" })



SarychUI.RegisterUIMap("ruRU", { ["ui.nameplates.flexible.deep_settings"] = "Глубокие настройки" })





SarychUI.RegisterUIMap("ruRU", {

    ["ui.floating_text.native.general"] = "Основное",

    ["ui.floating_text.native.title"] = "Текст боя",

    ["ui.floating_text.native.target_damage"] = "Урон цели",

    ["ui.floating_text.native.target_effects"] = "Эффекты цели",

    ["ui.floating_text.native.periodic_damage"] = "Периодический урон",

    ["ui.floating_text.native.other_effects"] = "Показывать для целей других игроков",

    ["ui.floating_text.native.pet_damage"] = "Урон, нанесённый питомцем",

    ["ui.floating_text.native.healing"] = "Лечение",

    ["ui.floating_text.native.enabled"] = "Отображать мой всплывающий текст боя",

    ["ui.floating_text.native.misses"] = "Не достигшие цели удары",

    ["ui.floating_text.native.low_resources"] = "Малый запас маны и здоровья",

    ["ui.floating_text.native.reduction"] = "Снижение урона",

    ["ui.floating_text.native.energy"] = "Восполнение энергии",

    ["ui.floating_text.native.reputation"] = "Изменение отношения",

    ["ui.floating_text.native.periodic_energy"] = "Периодическое восполнение",

    ["ui.floating_text.native.reactives"] = "Контратакующие заклинания",

    ["ui.floating_text.native.honor"] = "Честь",

    ["ui.floating_text.native.healers"] = "Дружественные целители",

    ["ui.floating_text.native.auras"] = "Ауры",

    ["ui.floating_text.native.combat_state"] = "Состояние боя",

    ["ui.floating_text.native.combo"] = "Длина серии приёмов",

    ["ui.floating_text.native.mode"] = "Режим",

    ["ui.floating_text.native.up"] = "Прокрутка вверх",

    ["ui.floating_text.native.down"] = "Прокрутка вниз",

    ["ui.floating_text.native.arc"] = "Дуга",

})



SarychUI.RegisterUIMap("ruRU", { ["ui.arena.tab_binding_description"] = "Tab выбирает ближайшего игрока-противника, не учитывая питомцев." })





SarychUI.RegisterUIMap("ruRU", {

    ["ui.floating_text.style.title"] = "Стиль текста",

    ["ui.floating_text.style.design"] = "Стиль чисел",

    ["ui.floating_text.style.plane"] = "Порядок отображения",

    ["ui.floating_text.style.stroke"] = "Стиль обводки",

    ["ui.floating_text.style.classic"] = "Классический",

    ["ui.floating_text.style.midnight"] = "Midnight",

    ["ui.floating_text.style.legion"] = "Legion",

    ["ui.floating_text.style.under"] = "Под индикаторами",

    ["ui.floating_text.style.above"] = "Над индикаторами",

    ["ui.floating_text.style.feel"] = "Движение и размер",

    ["ui.floating_text.style.size"] = "Размер, %",

    ["ui.floating_text.style.speed"] = "Скорость, %",

    ["ui.floating_text.style.spread"] = "Разброс, %",

    ["ui.floating_text.style.gravity"] = "Гравитация, %",

    ["ui.floating_text.style.crit"] = "Увеличение критических попаданий, %",

    ["ui.floating_text.style.rainbow"] = "Скорость смены цветов, /с",

    ["ui.floating_text.style.reset_confirm"] = "Сбросить настройки стиля текста к значениям по умолчанию?",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.floating_text.style.color"] = "Цвет",

    ["ui.floating_text.style.prism"] = "Радужный цвет",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.floating_text.style.deep_settings"] = "Глубокие настройки",

    ["ui.floating_text.style.grouping"] = "Разделитель чисел",

    ["ui.floating_text.style.comma"] = "Запятая (1,234,567)",

    ["ui.floating_text.style.dot"] = "Точка (1.234.567)",

})



SarychUI.RegisterUIMap("ruRU", {

    ["ui.unit_outlines.title"] = "Контурная подсветка объектов",

    ["ui.unit_outlines.who"] = "Показывать на",

    ["ui.unit_outlines.target"] = "Выбранная цель",

    ["ui.unit_outlines.self"] = "Персонаж",

    ["ui.unit_outlines.hostile"] = "Враждебные игроки",

    ["ui.unit_outlines.friendly"] = "Дружественные игроки",

    ["ui.unit_outlines.width"] = "Толщина, пикс.",

    ["ui.unit_outlines.scale"] = "Масштабировать с разрешением",

    ["ui.unit_outlines.strength"] = "Интенсивность, %",

    ["ui.unit_outlines.side"] = "Сторона контура",

    ["ui.unit_outlines.outside"] = "Снаружи",

    ["ui.unit_outlines.inside"] = "Внутри",

    ["ui.unit_outlines.both"] = "С обеих сторон",

    ["ui.unit_outlines.reset_confirm"] = "Сбросить настройки контурной подсветки к значениям по умолчанию?",

    ["ui.bags.split_space"] = "Для разделения перед обменом нужна свободная ячейка в подходящей сумке.",

    ["ui.bags.split_wait"] = "Дождитесь завершения разделения предметов.",

    ["ui.bags.split_incomplete"] = "Не удалось вернуть разделённый стак на курсор. Проверьте предметы в сумке.",

    ["ui.aura_tracking.compact_single"] = "Компактный вид одного эффекта",

    ["ui.arena.hide_team_counts"] = "Скрывать количество игроков в командах",

    ["ui.arena.team_counts_on_change"] = "Ненадолго показывать при изменении числа игроков",
    ["ui.arena.hide_team_counts_note"] = "Убирает счётчик обеих команд вверху экрана.",

    ["ui.party_abilities.trinkets_inside_frame"] = "Показывать тринкеты внутри рамки",

})



SarychUI.RegisterUIMap("ruRU", {
    ["ui.unit_frames.vehicle.pet_note"] = "В режиме Blizzard при транспорте малая рамка использует штатные положение и масштаб относительно игрока. Ваши настройки сохранены.",
    ["ui.unit_frames.vehicle.status"] = "Рамка игрока и транспорт",
})


SarychUI.RegisterUIMap("ruRU", {
    ["ui.unit_frames.vehicle.anchor_conflict"] = "Конфликт привязки PlayerFrame: отключите перемещение рамки другим аддоном и перезагрузите интерфейс.",
    ["ui.unit_frames.vehicle.frames_pending"] = "Ожидает загрузки рамок Blizzard.",
    ["ui.unit_frames.vehicle.combat_pending"] = "Изменение позиции ожидает окончания боя.",
    ["ui.unit_frames.vehicle.invalid_request"] = "Запрос перемещения отклонён: проверьте настройки координат.",
})
