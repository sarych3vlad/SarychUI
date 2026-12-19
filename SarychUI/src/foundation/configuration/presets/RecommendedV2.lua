-- Immutable wire baseline 2, 2026-12-19. Apply once to baseline 1, never to
-- live AceDB data. Capability filtering belongs on the destination copy.
local S = SarychUI
local v1 = S.ProfileBaseline
local v2 = S.ProfileData.Patch(v1, {
	[1] = "patch",
	[2] = {
		["_clientSettings"] = {
			[1] = "set",
			[2] = {
				["alwaysShowActionBars"] = "0",
				["bars"] = {
					[1] = true,
					[2] = true,
					[3] = false,
					[4] = false,
				},
				["cameraDistanceMax"] = "50",
				["cameraDistanceMaxFactor"] = "2",
				["lockActionBars"] = "1",
				["nameplateAllowOverlap"] = "1",
				["nameplateShowEnemies"] = "1",
				["nameplateShowEnemyGuardians"] = "1",
				["nameplateShowEnemyPets"] = "1",
				["nameplateShowEnemyTotems"] = "1",
				["nameplateShowFriendlyGuardians"] = "1",
				["nameplateShowFriendlyPets"] = "1",
				["nameplateShowFriendlyTotems"] = "1",
				["nameplateShowFriends"] = "0",
				["secureAbilityToggle"] = "1",
			},
		},
		["_linkedAddonProfiles"] = {
			[1] = "patch",
			[2] = {
				["ElvUI_NamePlates"] = {
					[1] = "patch",
					[2] = {
						["nameplates"] = {
							[1] = "patch",
							[2] = {
								["units"] = {
									[1] = "patch",
									[2] = {
										["ENEMY_NPC"] = {
											[1] = "patch",
											[2] = {
												["comboPoints"] = {
													[1] = "patch",
													[2] = {
														["artAnchor"] = {
															[1] = "set",
															[2] = "BOTTOM",
														},
														["artScale"] = {
															[1] = "set",
															[2] = 0.8,
														},
														["style"] = {
															[1] = "set",
															[2] = "elvui",
														},
													},
												},
											},
										},
										["ENEMY_PLAYER"] = {
											[1] = "patch",
											[2] = {
												["comboPoints"] = {
													[1] = "patch",
													[2] = {
														["artAnchor"] = {
															[1] = "set",
															[2] = "BOTTOM",
														},
														["artScale"] = {
															[1] = "set",
															[2] = 0.8,
														},
														["style"] = {
															[1] = "set",
															[2] = "elvui",
														},
													},
												},
											},
										},
										["FRIENDLY_NPC"] = {
											[1] = "patch",
											[2] = {
												["castbar"] = {
													[1] = "patch",
													[2] = {
														["iconPosition"] = {
															[1] = "set",
															[2] = "LEFT",
														},
													},
												},
											},
										},
										["FRIENDLY_PLAYER"] = {
											[1] = "patch",
											[2] = {
												["castbar"] = {
													[1] = "patch",
													[2] = {
														["iconPosition"] = {
															[1] = "set",
															[2] = "LEFT",
														},
													},
												},
											},
										},
										["TARGET"] = {
											[1] = "patch",
											[2] = {
												["comboPoints"] = {
													[1] = "patch",
													[2] = {
														["artAnchor"] = {
															[1] = "set",
															[2] = "TOP",
														},
														["artScale"] = {
															[1] = "set",
															[2] = 0.4,
														},
														["artSpacing"] = {
															[1] = "set",
															[2] = 15,
														},
														["artXOffset"] = {
															[1] = "set",
															[2] = 0,
														},
														["artYOffset"] = {
															[1] = "set",
															[2] = 30,
														},
														["style"] = {
															[1] = "set",
															[2] = "sarych",
														},
													},
												},
											},
										},
									},
								},
							},
						},
					},
				},
			},
		},
		["_suiBaselineVersion"] = {
			[1] = "set",
			[2] = 2,
		},
		["addons"] = {
			[1] = "patch",
			[2] = {
				["Cheese"] = {
					[1] = "patch",
					[2] = {
						["glowStartAnim"] = {
							[1] = "set",
							[2] = true,
						},
						["glowType"] = {
							[1] = "set",
							[2] = "proc",
						},
					},
				},
				["autolos"] = {
					[1] = "patch",
					[2] = {
						["profiles"] = {
							[1] = "patch",
							[2] = {
								["classic"] = {
									[1] = "patch",
									[2] = {
										["anchorToName"] = {
											[1] = "set",
											[2] = true,
										},
									},
								},
								["legion"] = {
									[1] = "set",
									[2] = {
										["anchorToName"] = true,
										["font"] = "Friz Quadrata TT",
										["fontOutline"] = "NONE",
										["fontSize"] = 12,
										["offsetX"] = -95,
										["offsetY"] = -9,
										["shadowX"] = 0.5,
										["shadowY"] = -0.5,
									},
								},
							},
						},
					},
				},
				["pretty_lootalert"] = {
					[1] = "patch",
					[2] = {
						["castbarOffsetY"] = {
							[1] = "set",
							[2] = 50,
						},
					},
				},
				["pw_lossofcontrol"] = {
					[1] = "patch",
					[2] = {
						["compactSingle"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
			},
		},
		["modules"] = {
			[1] = "patch",
			[2] = {
				["arena"] = {
					[1] = "patch",
					[2] = {
						["arenaStartEnabled"] = {
							[1] = "set",
							[2] = true,
						},
						["frameType"] = {
							[1] = "set",
							[2] = "gladius",
						},
						["hideArenaTeamCountText"] = {
							[1] = "set",
							[2] = true,
						},
						["showArenaTeamCountOnChange"] = {
							[1] = "set",
							[2] = true,
						},
						["smoothBars"] = {
							[1] = "set",
							[2] = true,
						},
						["styles"] = {
							[1] = "patch",
							[2] = {
								["gladius"] = {
									[1] = "patch",
									[2] = {
										["barOpacity"] = {
											[1] = "set",
											[2] = 100,
										},
										["showTarget"] = {
											[1] = "set",
											[2] = false,
										},
									},
								},
							},
						},
						["timers"] = {
							[1] = "patch",
							[2] = {
								["eyes"] = {
									[1] = "patch",
									[2] = {
										["flashOnPulse"] = {
											[1] = "set",
											[2] = false,
										},
									},
								},
								["mechanics"] = {
									[1] = "set",
									[2] = {
										["enabled"] = true,
										["flashOnPulse"] = true,
										["point"] = "LEFT",
										["relativePoint"] = "CENTER",
										["scale"] = 1.1,
										["x"] = 95,
										["y"] = -122,
									},
								},
								["tremor"] = {
									[1] = "patch",
									[2] = {
										["flashOnPulse"] = {
											[1] = "set",
											[2] = true,
										},
									},
								},
							},
						},
					},
				},
				["bags"] = {
					[1] = "patch",
					[2] = {
						["bagControlsEnabled"] = {
							[1] = "set",
							[2] = true,
						},
						["elvui"] = {
							[1] = "patch",
							[2] = {
								["adiBagsCategories"] = {
									[1] = "set",
									[2] = false,
								},
								["positionEnabled"] = {
									[1] = "set",
									[2] = false,
								},
							},
						},
						["openAllOnBackpack"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
				["castbar"] = {
					[1] = "patch",
					[2] = {
						["castbarsEnabled"] = {
							[1] = "set",
							[2] = true,
						},
						["showPlayerIconTimer"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
				["cc"] = {
					[1] = "patch",
					[2] = {
						["auraTrackingExempt"] = {
							[1] = "set",
							[2] = true,
						},
						["fontSizeLarge"] = {
							[1] = "set",
							[2] = 14,
						},
						["fontSizeMedium"] = {
							[1] = "set",
							[2] = 14,
						},
						["gcdEdge"] = {
							[1] = "set",
							[2] = false,
						},
						["inviteSoundCS2"] = {
							[1] = "set",
							[2] = 1,
						},
						["nameplateAurasExempt"] = {
							[1] = "set",
							[2] = true,
						},
						["personalResourcesExempt"] = {
							[1] = "set",
							[2] = true,
						},
						["redThreshold"] = {
							[1] = "set",
							[2] = 5,
						},
						["showTenthsExceptions"] = {
							[1] = "set",
							[2] = false,
						},
						["tenthsLocations"] = {
							[1] = "patch",
							[2] = {
								["actionBars"] = {
									[1] = "set",
									[2] = false,
								},
								["auraTracking"] = {
									[1] = "set",
									[2] = false,
								},
								["trackedCooldowns"] = {
									[1] = "set",
									[2] = false,
								},
							},
						},
					},
				},
				["chat"] = {
					[1] = "patch",
					[2] = {
						["alwaysClassColor"] = {
							[1] = "set",
							[2] = false,
						},
						["channelShorteningMode"] = {
							[1] = "set",
							[2] = "auto",
						},
						["channelSquareBrackets"] = {
							[1] = "set",
							[2] = true,
						},
						["chatFontSizes"] = {
							[1] = "patch",
							[2] = {
								["ChatFrame1"] = {
									[1] = "set",
									[2] = 13,
								},
								["ChatFrame2"] = {
									[1] = "set",
									[2] = 13,
								},
								["ChatFrame3"] = {
									[1] = "set",
									[2] = 13,
								},
								["ChatFrame4"] = {
									[1] = "set",
									[2] = 13,
								},
								["ChatFrame5"] = {
									[1] = "set",
									[2] = 13,
								},
							},
						},
						["ctrlScrollToEdge"] = {
							[1] = "set",
							[2] = 1,
						},
						["historyLimit"] = {
							[1] = "set",
							[2] = 2500,
						},
						["historyLimitEnabled"] = {
							[1] = "set",
							[2] = true,
						},
						["spamCustomList"] = {
							[1] = "patch",
							[2] = {
								[1] = {
									[1] = "set",
									[2] = "[Анонс БГ]",
								},
								[10] = {
									[1] = "set",
									[2] = "Вы можете голосовать за сервер в личном кабинете",
								},
								[11] = {
									[1] = "set",
									[2] = "Остерегайтесь подделок! Все актуальные адреса личных кабинетов находятся на нашем главном сайте",
								},
								[12] = {
									[1] = "set",
									[2] = "Если Вы испытываете проблемы, когда квестовый предмет долго не выпадает с моба",
								},
								[13] = {
									[1] = "set",
									[2] = "Ознакомьтесь пожалуйста с темой",
								},
								[14] = {
									[1] = "set",
									[2] = "За битву на рейтинговом поле боя ты можешь получить боевые монеты! Надо торопиться, это долго не продлится!",
								},
								[15] = {
									[1] = "set",
									[2] = "Перед завершением торговли пожалуйста проверьте передаваемые предметы и количество золота",
								},
								[16] = {
									[1] = "set",
									[2] = "На этой неделе доступно Плато Солнечного Колодца на героической сложности!",
								},
								[2] = {
									[1] = "set",
									[2] = "Авто-объявление",
								},
								[3] = {
									[1] = "set",
									[2] = "Рейтинговое поле боя",
								},
								[4] = {
									[1] = "set",
									[2] = "Welcome to World of Warcraft Server - WoW Circle",
								},
								[5] = {
									[1] = "set",
									[2] = "На этой неделе доступен Наксрамас на героической сложности!",
								},
								[6] = {
									[1] = "set",
									[2] = "Отключить путешествия во времени по подземельям Короля Лича",
								},
								[7] = {
									[1] = "set",
									[2] = "В личном кабинете имеется магазин, в котором вы можете воспользоваться множеством услуг, счет бонусов можно пополнить множеством разных способов",
								},
								[8] = {
									[1] = "set",
									[2] = "Наши официальные веб ресурсы",
								},
								[9] = {
									[1] = "set",
									[2] = "Если у вашего персонажа появилась какая-то проблема, то сначала воспользуйтесь услугой AntiError в личном кабинете, а только потом пишите на форум",
								},
							},
						},
						["spamEnabledList"] = {
							[1] = "patch",
							[2] = {
								[1] = {
									[1] = "set",
									[2] = "[Анонс БГ]",
								},
								[10] = {
									[1] = "set",
									[2] = "Вы можете голосовать за сервер в личном кабинете",
								},
								[11] = {
									[1] = "set",
									[2] = "Остерегайтесь подделок! Все актуальные адреса личных кабинетов находятся на нашем главном сайте",
								},
								[12] = {
									[1] = "set",
									[2] = "Если Вы испытываете проблемы, когда квестовый предмет долго не выпадает с моба",
								},
								[13] = {
									[1] = "set",
									[2] = "Ознакомьтесь пожалуйста с темой",
								},
								[14] = {
									[1] = "set",
									[2] = "За битву на рейтинговом поле боя ты можешь получить боевые монеты! Надо торопиться, это долго не продлится!",
								},
								[15] = {
									[1] = "set",
									[2] = "Перед завершением торговли пожалуйста проверьте передаваемые предметы и количество золота",
								},
								[16] = {
									[1] = "set",
									[2] = "На этой неделе доступно Плато Солнечного Колодца на героической сложности!",
								},
								[2] = {
									[1] = "set",
									[2] = "Авто-объявление",
								},
								[3] = {
									[1] = "set",
									[2] = "Рейтинговое поле боя",
								},
								[4] = {
									[1] = "set",
									[2] = "Welcome to World of Warcraft Server - WoW Circle",
								},
								[5] = {
									[1] = "set",
									[2] = "На этой неделе доступен Наксрамас на героической сложности!",
								},
								[6] = {
									[1] = "set",
									[2] = "Отключить путешествия во времени по подземельям Короля Лича",
								},
								[7] = {
									[1] = "set",
									[2] = "В личном кабинете имеется магазин, в котором вы можете воспользоваться множеством услуг, счет бонусов можно пополнить множеством разных способов",
								},
								[8] = {
									[1] = "set",
									[2] = "Наши официальные веб ресурсы",
								},
								[9] = {
									[1] = "set",
									[2] = "Если у вашего персонажа появилась какая-то проблема, то сначала воспользуйтесь услугой AntiError в личном кабинете, а только потом пишите на форум",
								},
							},
						},
					},
				},
				["floating_text"] = {
					[1] = "patch",
					[2] = {
						["healPlusX"] = {
							[1] = "set",
							[2] = -250,
						},
						["incomingGrouping"] = {
							[1] = "set",
							[2] = true,
						},
					},
				},
				["frame"] = {
					[1] = "patch",
					[2] = {
						["combatIndicatorFocusTimerSize"] = {
							[1] = "set",
							[2] = 12,
						},
						["combatIndicatorPlayerTimerPosition"] = {
							[1] = "set",
							[2] = "LEFT",
						},
						["combatIndicatorPlayerTimerSize"] = {
							[1] = "set",
							[2] = 12,
						},
						["combatIndicatorStyle"] = {
							[1] = "set",
							[2] = "blizzard",
						},
						["combatIndicatorTargetTimerSize"] = {
							[1] = "set",
							[2] = 12,
						},
						["combatIndicatorTimer"] = {
							[1] = "set",
							[2] = 1,
						},
						["combatIndicatorTimerPosition"] = {
							[1] = "set",
							[2] = "RIGHT",
						},
						["combatIndicatorTimerSize"] = {
							[1] = "set",
							[2] = 14,
						},
						["combatIndicatorTimerX"] = {
							[1] = "set",
							[2] = 0,
						},
						["combatIndicatorTimerY"] = {
							[1] = "set",
							[2] = 0,
						},
						["combatPseudo"] = {
							[1] = "set",
							[2] = {
								["DEATHKNIGHT"] = true,
								["HUNTER"] = true,
								["MAGE"] = true,
								["SHAMAN"] = false,
								["WARLOCK"] = true,
								["casting"] = true,
								["enabled"] = false,
							},
						},
						["healthPercentScale"] = {
							[1] = "set",
							[2] = 1,
						},
						["healthPercentScaleEnabled"] = {
							[1] = "set",
							[2] = false,
						},
						["shortStatusValues"] = {
							[1] = "set",
							[2] = false,
						},
						["shortValueDecimal"] = {
							[1] = "set",
							[2] = ".",
						},
						["shortValueSuffix"] = {
							[1] = "set",
							[2] = "K",
						},
						["threatTextEnabled"] = {
							[1] = "set",
							[2] = false,
						},
						["threatTextFocus"] = {
							[1] = "set",
							[2] = true,
						},
						["threatTextFocusScale"] = {
							[1] = "set",
							[2] = 0.9,
						},
						["threatTextFocusX"] = {
							[1] = "set",
							[2] = 0,
						},
						["threatTextFocusY"] = {
							[1] = "set",
							[2] = 4,
						},
						["threatTextTarget"] = {
							[1] = "set",
							[2] = true,
						},
						["threatTextTargetScale"] = {
							[1] = "set",
							[2] = 0.9,
						},
						["threatTextTargetX"] = {
							[1] = "set",
							[2] = 0,
						},
						["threatTextTargetY"] = {
							[1] = "set",
							[2] = 4,
						},
					},
				},
				["group_frames"] = {
					[1] = "patch",
					[2] = {
						["castbarEnabled"] = {
							[1] = "set",
							[2] = true,
						},
						["fullHealthDimming"] = {
							[1] = "set",
							[2] = 0,
						},
						["myTimedBuffScale"] = {
							[1] = "set",
							[2] = 100,
						},
						["onlyMyTimedBuffs"] = {
							[1] = "set",
							[2] = false,
						},
						["presets"] = {
							[1] = "patch",
							[2] = {
								["(10)"] = {
									[1] = "set",
									[2] = {
										["allySettings"] = {
											["contexts"] = {
												["arena"] = true,
												["group"] = true,
												["raid"] = false,
											},
											["displayMode"] = "all",
											["enabled"] = false,
											["layouts"] = {
												["blizzard"] = {
													["cooldownEdge"] = true,
													["growth"] = "RIGHT",
													["perRow"] = 5,
													["side"] = "RIGHT",
													["size"] = 24,
													["spacing"] = 3,
													["x"] = 2,
													["y"] = 6,
												},
												["compact"] = {
													["adaptiveTwoRows"] = true,
													["cooldownEdge"] = true,
													["growth"] = "LEFT",
													["perRow"] = 5,
													["side"] = "LEFT",
													["size"] = 31,
													["spacing"] = 4,
													["x"] = -11,
													["y"] = 17,
												},
											},
											["showPlayer"] = true,
										},
										["moduleSettings"] = {
											["auraBlacklistEnabled"] = false,
											["castbarEnabled"] = false,
											["castbarHidePlayer"] = true,
											["classicCastbarFree"] = false,
											["classicCastbarPositions"] = {
											},
											["classicCastbarScale"] = 1,
											["classicCastbarScaleEnabled"] = true,
											["classicFrameScale"] = 1,
											["classicFrameScaleEnabled"] = true,
											["classicFrameSpacing"] = 12,
											["enabled"] = true,
											["groupBuffBlacklist"] = {
											},
											["groupDebuffBlacklist"] = {
											},
											["groupVisibility"] = {
												[1] = true,
												[2] = true,
												[3] = true,
												[4] = true,
												[5] = true,
												[6] = false,
												[7] = false,
												[8] = false,
											},
											["muteFullHealth"] = false,
											["myTimedBuffScale"] = 100,
											["nameFontSize"] = 10,
											["nameFontSizeEnabled"] = false,
											["showPartyTargets"] = true,
											["showQuickControls"] = true,
											["snapToPanel"] = true,
										},
										["partyFrames"] = "1",
										["position"] = {
											["bottomOffset"] = 392.7027171823144,
											["bottomPoint"] = "BOTTOM",
											["isDynamic"] = false,
											["leftOffset"] = 0,
											["leftPoint"] = "ATTACHED",
											["topOffset"] = 135.0000259187639,
											["topPoint"] = "TOP",
										},
										["settings"] = {
											["autoActivate10Players"] = false,
											["autoActivate15Players"] = true,
											["autoActivate25Players"] = true,
											["autoActivate2Players"] = false,
											["autoActivate3Players"] = false,
											["autoActivate40Players"] = true,
											["autoActivate5Players"] = false,
											["autoActivatePvE"] = true,
											["autoActivatePvP"] = false,
											["autoActivateSpec1"] = true,
											["autoActivateSpec2"] = true,
											["displayAggroHighlight"] = true,
											["displayBorder"] = true,
											["displayHealPrediction"] = true,
											["displayMainTankAndAssist"] = true,
											["displayNonBossDebuffs"] = true,
											["displayOnlyDispellableDebuffs"] = false,
											["displayPets"] = true,
											["displayPowerBar"] = true,
											["frameHeight"] = 46,
											["frameWidth"] = 76,
											["healthText"] = "perc",
											["horizontalGroups"] = false,
											["keepGroupsTogether"] = true,
											["locked"] = true,
											["shown"] = true,
											["sortBy"] = "group",
											["useClassColors"] = true,
										},
										["sortOrder"] = "NONE",
									},
								},
								["(25)"] = {
									[1] = "set",
									[2] = {
										["allySettings"] = {
											["contexts"] = {
												["arena"] = true,
												["group"] = true,
												["raid"] = false,
											},
											["displayMode"] = "all",
											["enabled"] = false,
											["layouts"] = {
												["blizzard"] = {
													["cooldownEdge"] = true,
													["growth"] = "RIGHT",
													["perRow"] = 5,
													["side"] = "RIGHT",
													["size"] = 24,
													["spacing"] = 3,
													["x"] = 2,
													["y"] = 6,
												},
												["compact"] = {
													["adaptiveTwoRows"] = true,
													["cooldownEdge"] = true,
													["growth"] = "LEFT",
													["perRow"] = 5,
													["side"] = "LEFT",
													["size"] = 31,
													["spacing"] = 4,
													["x"] = -11,
													["y"] = 17,
												},
											},
											["showPlayer"] = true,
										},
										["moduleSettings"] = {
											["auraBlacklistEnabled"] = false,
											["castbarEnabled"] = false,
											["castbarHidePlayer"] = true,
											["classicCastbarFree"] = false,
											["classicCastbarPositions"] = {
											},
											["classicCastbarScale"] = 1,
											["classicCastbarScaleEnabled"] = true,
											["classicFrameScale"] = 1,
											["classicFrameScaleEnabled"] = true,
											["classicFrameSpacing"] = 12,
											["enabled"] = true,
											["groupBuffBlacklist"] = {
											},
											["groupDebuffBlacklist"] = {
											},
											["groupVisibility"] = {
												[1] = true,
												[2] = true,
												[3] = true,
												[4] = true,
												[5] = true,
												[6] = false,
												[7] = false,
												[8] = false,
											},
											["muteFullHealth"] = false,
											["myTimedBuffScale"] = 100,
											["nameFontSize"] = 10,
											["nameFontSizeEnabled"] = false,
											["showPartyTargets"] = true,
											["showQuickControls"] = true,
											["snapToPanel"] = true,
										},
										["partyFrames"] = "1",
										["position"] = {
											["bottomOffset"] = 270.9008988887142,
											["bottomPoint"] = "BOTTOM",
											["isDynamic"] = false,
											["leftOffset"] = 0,
											["leftPoint"] = "ATTACHED",
											["topOffset"] = 135.0000259187639,
											["topPoint"] = "TOP",
										},
										["settings"] = {
											["autoActivate10Players"] = false,
											["autoActivate15Players"] = true,
											["autoActivate25Players"] = true,
											["autoActivate2Players"] = false,
											["autoActivate3Players"] = false,
											["autoActivate40Players"] = true,
											["autoActivate5Players"] = false,
											["autoActivatePvE"] = true,
											["autoActivatePvP"] = false,
											["autoActivateSpec1"] = true,
											["autoActivateSpec2"] = true,
											["displayAggroHighlight"] = true,
											["displayBorder"] = true,
											["displayHealPrediction"] = true,
											["displayMainTankAndAssist"] = true,
											["displayNonBossDebuffs"] = true,
											["displayOnlyDispellableDebuffs"] = false,
											["displayPets"] = true,
											["displayPowerBar"] = true,
											["frameHeight"] = 46,
											["frameWidth"] = 76,
											["healthText"] = "perc",
											["horizontalGroups"] = false,
											["keepGroupsTogether"] = true,
											["locked"] = true,
											["shown"] = true,
											["sortBy"] = "group",
											["useClassColors"] = true,
										},
										["sortOrder"] = "NONE",
									},
								},
								["arena"] = {
									[1] = "set",
									[2] = {
										["allySettings"] = {
											["contexts"] = {
												["arena"] = true,
												["group"] = true,
												["raid"] = false,
											},
											["displayMode"] = "all",
											["enabled"] = true,
											["layouts"] = {
												["blizzard"] = {
													["cooldownEdge"] = true,
													["growth"] = "RIGHT",
													["perRow"] = 5,
													["side"] = "RIGHT",
													["size"] = 24,
													["spacing"] = 3,
													["x"] = 2,
													["y"] = 6,
												},
												["compact"] = {
													["adaptiveTwoRows"] = true,
													["cooldownEdge"] = true,
													["growth"] = "LEFT",
													["perRow"] = 5,
													["side"] = "LEFT",
													["size"] = 31,
													["spacing"] = 4,
													["x"] = -11,
													["y"] = 17,
												},
											},
											["showPlayer"] = true,
										},
										["moduleSettings"] = {
											["auraBlacklistEnabled"] = false,
											["castbarEnabled"] = true,
											["castbarHidePlayer"] = true,
											["classicCastbarFree"] = false,
											["classicCastbarPositions"] = {
											},
											["classicCastbarScale"] = 1,
											["classicCastbarScaleEnabled"] = true,
											["classicFrameScale"] = 1,
											["classicFrameScaleEnabled"] = true,
											["classicFrameSpacing"] = 12,
											["enabled"] = true,
											["groupBuffBlacklist"] = {
											},
											["groupDebuffBlacklist"] = {
											},
											["groupVisibility"] = {
												[1] = true,
												[2] = true,
												[3] = true,
												[4] = true,
												[5] = true,
												[6] = false,
												[7] = false,
												[8] = false,
											},
											["muteFullHealth"] = false,
											["myTimedBuffScale"] = 100,
											["nameFontSize"] = 10,
											["nameFontSizeEnabled"] = false,
											["showPartyTargets"] = true,
											["showQuickControls"] = false,
										},
										["partyFrames"] = "1",
										["position"] = {
											["bottomOffset"] = 52.52247221785494,
											["bottomPoint"] = "BOTTOM",
											["isDynamic"] = false,
											["leftOffset"] = 225.432440211943,
											["leftPoint"] = "LEFT",
											["topOffset"] = 412.4775144466335,
											["topPoint"] = "TOP",
										},
										["settings"] = {
											["autoActivate10Players"] = false,
											["autoActivate15Players"] = false,
											["autoActivate25Players"] = false,
											["autoActivate2Players"] = true,
											["autoActivate3Players"] = true,
											["autoActivate40Players"] = false,
											["autoActivate5Players"] = false,
											["autoActivatePvE"] = false,
											["autoActivatePvP"] = true,
											["autoActivateSpec1"] = true,
											["autoActivateSpec2"] = true,
											["displayAggroHighlight"] = true,
											["displayBorder"] = false,
											["displayHealPrediction"] = true,
											["displayMainTankAndAssist"] = true,
											["displayNonBossDebuffs"] = true,
											["displayOnlyDispellableDebuffs"] = false,
											["displayPets"] = true,
											["displayPowerBar"] = true,
											["frameHeight"] = 78,
											["frameWidth"] = 132,
											["healthText"] = "perc",
											["horizontalGroups"] = false,
											["keepGroupsTogether"] = false,
											["locked"] = true,
											["shown"] = true,
											["sortBy"] = "group",
											["useClassColors"] = true,
										},
										["sortOrder"] = "HIDE",
									},
								},
								["default"] = {
									[1] = "patch",
									[2] = {
										["allySettings"] = {
											[1] = "patch",
											[2] = {
												["enabled"] = {
													[1] = "set",
													[2] = false,
												},
											},
										},
										["moduleSettings"] = {
											[1] = "patch",
											[2] = {
												["castbarEnabled"] = {
													[1] = "set",
													[2] = true,
												},
												["myTimedBuffScale"] = {
													[1] = "set",
													[2] = 100,
												},
											},
										},
										["settings"] = {
											[1] = "patch",
											[2] = {
												["autoActivate2Players"] = {
													[1] = "set",
													[2] = false,
												},
												["autoActivate3Players"] = {
													[1] = "set",
													[2] = false,
												},
												["autoActivatePvP"] = {
													[1] = "set",
													[2] = false,
												},
											},
										},
									},
								},
							},
						},
						["showPartyTargets"] = {
							[1] = "set",
							[2] = false,
						},
						["snapToPanel"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
				["health_indicators"] = {
					[1] = "patch",
					[2] = {
						["classicHideElite"] = {
							[1] = "set",
							[2] = false,
						},
						["classicHideLevel"] = {
							[1] = "set",
							[2] = false,
						},
						["classicScaleEnabled"] = {
							[1] = "set",
							[2] = true,
						},
						["comboPoints"] = {
							[1] = "set",
							[2] = {
								["comboAnchor"] = "TOP",
								["comboScale"] = 0.6,
								["comboSpacing"] = 15,
								["comboY"] = 31,
								["enabled"] = true,
							},
						},
						["gcd"] = {
							[1] = "patch",
							[2] = {
								["profiles"] = {
									[1] = "patch",
									[2] = {
										["classic"] = {
											[1] = "patch",
											[2] = {
												["showPets"] = {
													[1] = "set",
													[2] = true,
												},
											},
										},
										["elvui"] = {
											[1] = "patch",
											[2] = {
												["showPets"] = {
													[1] = "set",
													[2] = true,
												},
											},
										},
										["legion"] = {
											[1] = "set",
											[2] = {
												["anchorToName"] = true,
												["enabled"] = true,
												["iconSize"] = 12,
												["iconZoom"] = 0,
												["nameAnchorDefaultsVersion"] = 2,
												["nameSide"] = "RIGHT",
												["offsetX"] = 0,
												["offsetY"] = 0,
												["showPets"] = true,
												["side"] = "LEFT",
											},
										},
									},
								},
							},
						},
						["scale"] = {
							[1] = "set",
							[2] = 0.85,
						},
						["unitFrameLayers"] = {
							[1] = "set",
							[2] = {
								["enabled"] = true,
							},
						},
					},
				},
				["infinite_ignore"] = {
					[1] = "set",
					[2] = {
						["enabled"] = false,
					},
				},
				["interface_style"] = {
					[1] = "patch",
					[2] = {
						["nameplateAuraBorders"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
				["loot_management"] = {
					[1] = "patch",
					[2] = {
						["quickDisenchant"] = {
							[1] = "set",
							[2] = false,
						},
						["quickDisenchantKey"] = {
							[1] = "set",
							[2] = 1,
						},
					},
				},
				["mainmenubar"] = {
					[1] = "patch",
					[2] = {
						["showFreeGryphons"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
				["minimap"] = {
					[1] = "patch",
					[2] = {
						["addonButtons"] = {
							[1] = "patch",
							[2] = {
								["icons"] = {
									[1] = "patch",
									[2] = {
										["LibDBIcon10_AtlasLoot"] = {
											[1] = "patch",
											[2] = {
												["angle"] = {
													[1] = "set",
													[2] = 190,
												},
											},
										},
										["LibDBIcon10_Details"] = {
											[1] = "patch",
											[2] = {
												["angle"] = {
													[1] = "set",
													[2] = 130,
												},
											},
										},
										["LibDBIcon10_WCollections - Collections"] = {
											[1] = "patch",
											[2] = {
												["angle"] = {
													[1] = "set",
													[2] = 300,
												},
											},
										},
										["LibDBIcon10_WCollections - Transmogrify"] = {
											[1] = "patch",
											[2] = {
												["angle"] = {
													[1] = "set",
													[2] = 320,
												},
											},
										},
										["LibDBIcon10_WeakAuras"] = {
											[1] = "patch",
											[2] = {
												["angle"] = {
													[1] = "set",
													[2] = 60,
												},
											},
										},
									},
								},
							},
						},
					},
				},
				["party_abilities"] = {
					[1] = "patch",
					[2] = {
						["enabled"] = {
							[1] = "set",
							[2] = false,
						},
						["enemySpells"] = {
							[1] = "set",
							[2] = {
								[10278] = {
									["class"] = "PALADIN",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.7098039215686275,
										[2] = 0.9529411764705882,
										[3] = 1,
										[4] = 1,
									},
									["order"] = 50,
									["useGlowColor"] = true,
								},
								[10308] = {
									["class"] = "PALADIN",
									["cooldown"] = 40,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[1044] = {
									["class"] = "PALADIN",
									["cooldown"] = 25,
									["enabled"] = true,
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 1,
										[2] = 0.3333333333333333,
										[3] = 0.392156862745098,
										[4] = 1,
									},
									["order"] = 20,
								},
								[10890] = {
									["class"] = "PRIEST",
									["cooldown"] = 27,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[11129] = {
									["class"] = "MAGE",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 20,
									["talentTab"] = 2,
								},
								[11578] = {
									["class"] = "WARRIOR",
									["cooldown"] = 13,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[11958] = {
									["class"] = "MAGE",
									["cooldown"] = 384,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 60,
									["talent"] = true,
									["talentIndex"] = 14,
									["talentTab"] = 3,
								},
								[12043] = {
									["class"] = "MAGE",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 90,
									["talent"] = true,
									["talentIndex"] = 16,
									["talentTab"] = 1,
								},
								[12051] = {
									["class"] = "MAGE",
									["cooldown"] = 240,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[12809] = {
									["class"] = "WARRIOR",
									["cooldown"] = 30,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 90,
									["talent"] = true,
									["talentIndex"] = 14,
									["talentTab"] = 3,
								},
								[13809] = {
									["class"] = "HUNTER",
									["cooldown"] = 28,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[14177] = {
									["class"] = "ROGUE",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 13,
									["talentTab"] = 1,
								},
								[14185] = {
									["class"] = "ROGUE",
									["cooldown"] = 300,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 90,
									["talent"] = true,
									["talentIndex"] = 14,
									["talentTab"] = 3,
								},
								[14311] = {
									["class"] = "HUNTER",
									["cooldown"] = 28,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[15487] = {
									["class"] = "PRIEST",
									["cooldown"] = 45,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 13,
									["talentTab"] = 3,
								},
								[16166] = {
									["class"] = "SHAMAN",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
									["talent"] = true,
									["talentIndex"] = 16,
									["talentTab"] = 1,
								},
								[16188] = {
									["class"] = "SHAMAN",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 13,
									["talentTab"] = 3,
								},
								[16979] = {
									["class"] = "DRUID",
									["cooldown"] = 15,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 14,
									["talentTab"] = 2,
								},
								[17116] = {
									["class"] = "DRUID",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 12,
									["talentTab"] = 3,
								},
								[1766] = {
									["class"] = "ROGUE",
									["cooldown"] = 10,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[17925] = {
									["class"] = "WARLOCK",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[18562] = {
									["class"] = "DRUID",
									["cooldown"] = 13,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 90,
									["talent"] = true,
									["talentIndex"] = 18,
									["talentTab"] = 3,
								},
								[18708] = {
									["class"] = "WARLOCK",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
									["talent"] = true,
									["talentIndex"] = 10,
									["talentTab"] = 2,
								},
								[19263] = {
									["class"] = "HUNTER",
									["cooldown"] = 90,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["order"] = 40,
								},
								[19503] = {
									["class"] = "HUNTER",
									["cooldown"] = 30,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 100,
									["talent"] = true,
									["talentIndex"] = 9,
									["talentTab"] = 3,
								},
								[1953] = {
									["class"] = "MAGE",
									["cooldown"] = 15,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[19574] = {
									["class"] = "HUNTER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 18,
									["talentTab"] = 1,
								},
								[19647] = {
									["class"] = "WARLOCK",
									["cooldown"] = 24,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[20549] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["race"] = "Tauren",
								},
								[20572] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
									["race"] = "Orc",
								},
								[20589] = {
									["class"] = "OTHER",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["race"] = "Gnome",
								},
								[20594] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 40,
									["race"] = "Dwarf",
								},
								[2094] = {
									["class"] = "ROGUE",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
								},
								[2139] = {
									["class"] = "MAGE",
									["cooldown"] = 24,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[22812] = {
									["class"] = "DRUID",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["order"] = 20,
								},
								[23989] = {
									["class"] = "HUNTER",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 90,
									["talent"] = true,
									["talentIndex"] = 14,
									["talentTab"] = 2,
								},
								[2565] = {
									["class"] = "WARRIOR",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["order"] = 60,
								},
								[26297] = {
									["class"] = "OTHER",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 90,
									["race"] = "Troll",
								},
								[26889] = {
									["class"] = "ROGUE",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 60,
								},
								[28730] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 100,
									["race"] = "BloodElf",
								},
								[29166] = {
									["class"] = "DRUID",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[30823] = {
									["class"] = "SHAMAN",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 60,
									["talent"] = true,
									["talentIndex"] = 26,
									["talentTab"] = 2,
								},
								[31224] = {
									["class"] = "ROGUE",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[31821] = {
									["class"] = "PALADIN",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 6,
									["talentTab"] = 1,
								},
								[33206] = {
									["class"] = "PRIEST",
									["cooldown"] = 144,
									["enabled"] = true,
									["glowType"] = "proc",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.9607843137254902,
										[2] = 0.9490196078431372,
										[3] = 1,
										[4] = 1,
									},
									["order"] = 50,
									["talent"] = true,
									["talentIndex"] = 25,
									["talentTab"] = 1,
									["useGlowColor"] = true,
								},
								[34433] = {
									["class"] = "PRIEST",
									["cooldown"] = 300,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[34490] = {
									["class"] = "HUNTER",
									["cooldown"] = 20,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 24,
									["talentTab"] = 2,
								},
								[36554] = {
									["class"] = "ROGUE",
									["cooldown"] = 20,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 110,
									["talent"] = true,
									["talentIndex"] = 25,
									["talentTab"] = 3,
								},
								[42292] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["excludeRace"] = "Human",
									["glowLines"] = 3,
									["glowType"] = "Pixel",
									["glowWhen"] = "ready",
									["highlight"] = 1,
									["icon"] = "Interface\\Icons\\INV_Jewelry_TrinketPVP_02",
									["itemName"] = "PvP Trinket",
									["order"] = 10,
									["trinket"] = true,
								},
								[42950] = {
									["class"] = "MAGE",
									["cooldown"] = 20,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 25,
									["talentTab"] = 2,
								},
								[44572] = {
									["class"] = "MAGE",
									["cooldown"] = 30,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
									["talent"] = true,
									["talentIndex"] = 28,
									["talentTab"] = 3,
								},
								[45438] = {
									["class"] = "MAGE",
									["cooldown"] = 300,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.00784313725490196,
										[2] = 0.2745098039215687,
										[3] = 0.5411764705882353,
										[4] = 1,
									},
									["order"] = 40,
									["useGlowColor"] = false,
								},
								[46924] = {
									["class"] = "WARRIOR",
									["cooldown"] = 90,
									["enabled"] = true,
									["glowType"] = "proc",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 31,
									["talentTab"] = 1,
								},
								[46968] = {
									["class"] = "WARRIOR",
									["cooldown"] = 17,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 100,
									["talent"] = true,
									["talentIndex"] = 27,
									["talentTab"] = 3,
								},
								[47476] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
								},
								[47481] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 20,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 100,
								},
								[47528] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 10,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[47585] = {
									["class"] = "PRIEST",
									["cooldown"] = 75,
									["enabled"] = true,
									["glowType"] = "proc",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.6078431372549019,
										[2] = 0.2627450980392157,
										[3] = 1,
										[4] = 1,
									},
									["order"] = 60,
									["talent"] = true,
									["talentIndex"] = 27,
									["talentTab"] = 3,
									["useGlowColor"] = true,
								},
								[47847] = {
									["class"] = "WARLOCK",
									["cooldown"] = 20,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 60,
									["talent"] = true,
									["talentIndex"] = 23,
									["talentTab"] = 3,
								},
								[47996] = {
									["class"] = "WARRIOR",
									["cooldown"] = 15,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 40,
								},
								[48011] = {
									["class"] = "WARLOCK",
									["cooldown"] = 8,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[48020] = {
									["class"] = "WARLOCK",
									["cooldown"] = 30,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 40,
								},
								[48158] = {
									["class"] = "PRIEST",
									["cooldown"] = 12,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[48707] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 45,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.7411764705882353,
										[2] = 1,
										[3] = 0.4431372549019608,
										[4] = 1,
									},
									["order"] = 40,
									["useGlowColor"] = true,
								},
								[48743] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[48792] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 60,
								},
								[48825] = {
									["class"] = "PALADIN",
									["cooldown"] = 5,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 18,
									["talentTab"] = 1,
								},
								[48827] = {
									["class"] = "PALADIN",
									["cooldown"] = 30,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 100,
									["talent"] = true,
									["talentIndex"] = 22,
									["talentTab"] = 2,
								},
								[49012] = {
									["class"] = "HUNTER",
									["cooldown"] = 30,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 110,
									["talent"] = true,
									["talentIndex"] = 20,
									["talentTab"] = 3,
								},
								[49039] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
									["talent"] = true,
									["talentIndex"] = 8,
									["talentTab"] = 2,
								},
								[49203] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 20,
									["talentTab"] = 2,
								},
								[49206] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.2666666666666667,
										[2] = 0.06274509803921569,
										[3] = 1,
										[4] = 1,
									},
									["order"] = 120,
									["talent"] = true,
									["talentIndex"] = 31,
									["talentTab"] = 3,
								},
								[49576] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 35,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[50334] = {
									["class"] = "DRUID",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
									["talent"] = true,
									["talentIndex"] = 30,
									["talentTab"] = 2,
								},
								[51052] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.2627450980392157,
										[2] = 0,
										[3] = 1,
										[4] = 1,
									},
									["order"] = 110,
									["talent"] = true,
									["talentIndex"] = 22,
									["talentTab"] = 3,
								},
								[51271] = {
									["class"] = "DEATHKNIGHT",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["order"] = 90,
									["talent"] = true,
									["talentIndex"] = 24,
									["talentTab"] = 2,
								},
								[51490] = {
									["class"] = "SHAMAN",
									["cooldown"] = 45,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 40,
									["talent"] = true,
									["talentIndex"] = 25,
									["talentTab"] = 1,
								},
								[51514] = {
									["class"] = "SHAMAN",
									["cooldown"] = 45,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[51690] = {
									["class"] = "ROGUE",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 28,
									["talentTab"] = 2,
								},
								[51713] = {
									["class"] = "ROGUE",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 100,
									["talent"] = true,
									["talentIndex"] = 28,
									["talentTab"] = 3,
								},
								[51722] = {
									["class"] = "ROGUE",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 40,
								},
								[53201] = {
									["class"] = "DRUID",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowType"] = "ACShine",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.9725490196078431,
										[2] = 0.996078431372549,
										[3] = 1,
										[4] = 1,
									},
									["order"] = 40,
									["talent"] = true,
									["talentIndex"] = 28,
									["talentTab"] = 1,
									["useGlowColor"] = true,
								},
								[53271] = {
									["class"] = "HUNTER",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 60,
								},
								[54428] = {
									["class"] = "PALADIN",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
								[57994] = {
									["class"] = "SHAMAN",
									["cooldown"] = 6,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[58984] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
									["race"] = "NightElf",
								},
								[59752] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowLines"] = 3,
									["glowType"] = "Pixel",
									["glowWhen"] = "ready",
									["highlight"] = 1,
									["order"] = 20,
									["race"] = "Human",
								},
								[60192] = {
									["class"] = "HUNTER",
									["cooldown"] = 28,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[61336] = {
									["class"] = "DRUID",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowType"] = "border",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.9294117647058824,
										[2] = 0.8470588235294118,
										[3] = 0.4784313725490196,
										[4] = 1,
									},
									["order"] = 60,
									["talent"] = true,
									["talentIndex"] = 7,
									["talentTab"] = 2,
									["useGlowColor"] = true,
								},
								[6346] = {
									["class"] = "PRIEST",
									["cooldown"] = 180,
									["enabled"] = true,
									["glowFrequency"] = -0.1,
									["glowLength"] = 6.45,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.5450980392156862,
										[2] = 0,
										[3] = 1,
										[4] = 1,
									},
									["order"] = 40,
								},
								[64044] = {
									["class"] = "PRIEST",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 80,
									["talent"] = true,
									["talentIndex"] = 23,
									["talentTab"] = 3,
								},
								[642] = {
									["class"] = "PALADIN",
									["cooldown"] = 300,
									["enabled"] = true,
									["glowType"] = "proc",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 0.9137254901960784,
										[2] = 0.6784313725490196,
										[3] = 0.9294117647058824,
										[4] = 1,
									},
									["order"] = 60,
									["useGlowColor"] = true,
								},
								[64205] = {
									["class"] = "PALADIN",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 1,
										[2] = 0.05098039215686274,
										[3] = 0,
										[4] = 1,
									},
									["order"] = 90,
									["talent"] = true,
									["talentIndex"] = 6,
									["talentTab"] = 2,
								},
								[6552] = {
									["class"] = "WARRIOR",
									["cooldown"] = 10,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 10,
								},
								[66008] = {
									["class"] = "PALADIN",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 110,
									["talent"] = true,
									["talentIndex"] = 18,
									["talentTab"] = 3,
								},
								[67481] = {
									["class"] = "HUNTER",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 50,
								},
								[676] = {
									["class"] = "WARRIOR",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 70,
								},
								[6940] = {
									["class"] = "PALADIN",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 1,
										[2] = 0.07058823529411765,
										[3] = 0,
										[4] = 1,
									},
									["order"] = 40,
								},
								[71607] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["icon"] = "Interface\\Icons\\INV_Jewelcrafting_Gem_28",
									["item"] = 50354,
									["itemName"] = "Bauble of True Blood",
									["order"] = 110,
									["trinket"] = true,
								},
								[72] = {
									["class"] = "WARRIOR",
									["cooldown"] = 12,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[7744] = {
									["class"] = "OTHER",
									["cooldown"] = 120,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 60,
									["race"] = "Scourge",
								},
								[8177] = {
									["class"] = "SHAMAN",
									["cooldown"] = 15,
									["enabled"] = true,
									["glowType"] = "border",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["highlightColor"] = {
										[1] = 1,
										[2] = 0.7490196078431373,
										[3] = 0,
										[4] = 1,
									},
									["order"] = 30,
									["useGlowColor"] = true,
								},
								[8643] = {
									["class"] = "ROGUE",
									["cooldown"] = 20,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 20,
								},
								[871] = {
									["class"] = "WARRIOR",
									["cooldown"] = 300,
									["enabled"] = true,
									["glowType"] = "Pixel",
									["glowWhen"] = "active",
									["highlight"] = 1,
									["order"] = 50,
								},
								[8983] = {
									["class"] = "DRUID",
									["cooldown"] = 60,
									["enabled"] = true,
									["glowWhen"] = "cooldown",
									["order"] = 30,
								},
							},
						},
						["enemyViews"] = {
							[1] = "patch",
							[2] = {
								["Aesa"] = {
									[1] = "patch",
									[2] = {
										["columnSpacing"] = {
											[1] = "set",
											[2] = 3,
										},
									},
								},
							},
						},
						["glowDefaultsVersion"] = {
							[1] = "set",
							[2] = 2,
						},
						["pvpTrinketRaceVersion"] = {
							[1] = "set",
							[2] = 2,
						},
						["spells"] = {
							[1] = "patch",
							[2] = {
								[42292] = {
									[1] = "patch",
									[2] = {
										["glowLines"] = {
											[1] = "set",
											[2] = 3,
										},
										["glowType"] = {
											[1] = "set",
											[2] = "Pixel",
										},
										["glowWhen"] = {
											[1] = "set",
											[2] = "ready",
										},
										["highlight"] = {
											[1] = "set",
											[2] = 1,
										},
									},
								},
								[59752] = {
									[1] = "patch",
									[2] = {
										["glowLines"] = {
											[1] = "set",
											[2] = 3,
										},
										["glowType"] = {
											[1] = "set",
											[2] = "Pixel",
										},
										["glowWhen"] = {
											[1] = "set",
											[2] = "ready",
										},
										["highlight"] = {
											[1] = "set",
											[2] = 1,
										},
									},
								},
							},
						},
						["trinketsInsideFrame"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
				["plates_auras"] = {
					[1] = "patch",
					[2] = {
						["disabledGroups"] = {
							[1] = "set",
							[2] = {
							},
						},
						["onlyMyAuras"] = {
							[1] = "set",
							[2] = false,
						},
						["profiles"] = {
							[1] = "patch",
							[2] = {
								["classic"] = {
									[1] = "patch",
									[2] = {
										["display"] = {
											[1] = "patch",
											[2] = {
												["cooldownEnabled"] = {
													[1] = "set",
													[2] = true,
												},
												["secondControl"] = {
													[1] = "set",
													[2] = false,
												},
											},
										},
									},
								},
								["elvui"] = {
									[1] = "patch",
									[2] = {
										["display"] = {
											[1] = "patch",
											[2] = {
												["cooldownEnabled"] = {
													[1] = "set",
													[2] = true,
												},
												["secondControl"] = {
													[1] = "set",
													[2] = true,
												},
											},
										},
									},
								},
								["legion"] = {
									[1] = "set",
									[2] = {
										["display"] = {
											["alpha"] = 1,
											["cooldownEnabled"] = true,
											["nativeDebuffColors"] = false,
											["scale"] = 1,
											["secondControl"] = false,
										},
										["layout"] = {
											["player"] = {
												["altRight"] = false,
												["spacing"] = 2,
												["standardIcons"] = false,
											},
										},
										["positions"] = {
											["CastX"] = 50,
											["CastY"] = 0,
											["CentrY"] = 47,
											["OtherX"] = 35,
											["OtherY"] = 0,
											["PlayerOffsetY"] = -7,
											["RightX"] = 5,
											["RightY"] = -15,
										},
										["rightYVersion"] = 1,
										["sizes"] = {
											["ICON_SIZE_CAST"] = 46,
											["ICON_SIZE_CONTROL"] = 46,
											["ICON_SIZE_MOBILITY"] = 30,
											["ICON_SIZE_OTHER"] = 30,
											["ICON_SIZE_PLAYER"] = 28,
											["ICON_SIZE_PLAYER_HEIGHT"] = 20,
											["ICON_SIZE_PLAYER_WIDTH"] = 30,
											["MAX_AURAS"] = 1,
											["MAX_PLAYER_AURAS"] = 6,
										},
									},
								},
							},
						},
						["showUnregisteredDebuffs"] = {
							[1] = "set",
							[2] = false,
						},
						["unregisteredDebuffsFromOthers"] = {
							[1] = "set",
							[2] = false,
						},
					},
				},
				["player_resources"] = {
					[1] = "patch",
					[2] = {
						["personalAuraBlacklist"] = {
							[1] = "set",
							[2] = {
							},
						},
						["plate"] = {
							[1] = "patch",
							[2] = {
								["barTexture"] = {
									[1] = "set",
									[2] = "default",
								},
								["comboAnchor"] = {
									[1] = "set",
									[2] = "BOTTOM",
								},
								["comboScale"] = {
									[1] = "set",
									[2] = 0.75,
								},
								["comboSpacing"] = {
									[1] = "set",
									[2] = 15,
								},
								["comboY"] = {
									[1] = "set",
									[2] = 0,
								},
								["gap"] = {
									[1] = "set",
									[2] = 1,
								},
								["healthHeight"] = {
									[1] = "set",
									[2] = 4.8,
								},
								["nativeAnchor"] = {
									[1] = "set",
									[2] = 1,
								},
								["nativeBottomInset"] = {
									[1] = "set",
									[2] = 0.2,
								},
								["nativeRuneAnchor"] = {
									[1] = "set",
									[2] = "BOTTOM",
								},
								["nativeRuneScale"] = {
									[1] = "set",
									[2] = 0.85,
								},
								["nativeRuneSpacing"] = {
									[1] = "set",
									[2] = 0,
								},
								["nativeRuneY"] = {
									[1] = "set",
									[2] = 1,
								},
								["nativeTopInset"] = {
									[1] = "set",
									[2] = 0.5,
								},
								["nativeTotemAnchor"] = {
									[1] = "set",
									[2] = "BOTTOM",
								},
								["nativeTotemScale"] = {
									[1] = "set",
									[2] = 0.8,
								},
								["nativeTotemSpacing"] = {
									[1] = "set",
									[2] = 0,
								},
								["nativeTotemY"] = {
									[1] = "set",
									[2] = 0,
								},
								["nativeX"] = {
									[1] = "set",
									[2] = 0,
								},
								["nativeY"] = {
									[1] = "set",
									[2] = -40,
								},
								["personalAuraAlignment"] = {
									[1] = "set",
									[2] = "LEFT",
								},
								["personalAuraCooldown"] = {
									[1] = "set",
									[2] = 1,
								},
								["personalAuraDuration"] = {
									[1] = "set",
									[2] = 60,
								},
								["personalAuraFlash"] = {
									[1] = "set",
									[2] = 1,
								},
								["personalAuraScale"] = {
									[1] = "set",
									[2] = 1.3,
								},
								["personalAuraText"] = {
									[1] = "set",
									[2] = 1,
								},
								["powerHeight"] = {
									[1] = "set",
									[2] = 4.8,
								},
								["showComboPoints"] = {
									[1] = "set",
									[2] = 0,
								},
								["showNativeRunes"] = {
									[1] = "set",
									[2] = 0,
								},
								["showNativeTotems"] = {
									[1] = "set",
									[2] = 0,
								},
								["showPersonalAuras"] = {
									[1] = "set",
									[2] = 1,
								},
								["width"] = {
									[1] = "set",
									[2] = 130,
								},
							},
						},
						["totems"] = {
							[1] = "delete",
						},
					},
				},
				["tools"] = {
					[1] = "patch",
					[2] = {
						["cameraDistanceLimit"] = {
							[1] = "set",
							[2] = 50,
						},
						["disenchantModifier"] = {
							[1] = "set",
							[2] = "ALT",
						},
						["enableCameraDistance"] = {
							[1] = "set",
							[2] = 0,
						},
						["enableEasyDisenchant"] = {
							[1] = "set",
							[2] = 0,
						},
					},
				},
				["unit_outlines"] = {
					[1] = "set",
					[2] = {
						["enabled"] = true,
					},
				},
				["visibility_control"] = {
					[1] = "patch",
					[2] = {
						["altModEnabled"] = {
							[1] = "set",
							[2] = true,
						},
						["altModKey"] = {
							[1] = "set",
							[2] = "ALT",
						},
					},
				},
			},
		},
	},
})
S.ProfileBaselines = { [1] = v1, [2] = v2 }
S.ProfileBaselineVersion = 2
S.ProfileBaseline = v2

-- AceDB omitted inherited values on logout. These are the old values of
-- precisely the schema entries that changed between versions 1 and 2.
S.ProfileV1Inherited = {
	["addons"] = {
		["pretty_lootalert"] = {
			["castbarOffsetY"] = 110,
		},
	},
	["modules"] = {
		["arena"] = {
			["frameType"] = "classic",
			["hideArenaTeamCountText"] = false,
			["showArenaTeamCountOnChange"] = false,
			["timers"] = {
				["tremor"] = {
					["flashOnPulse"] = false,
				},
			},
		},
		["bags"] = {
			["elvui"] = {
				["adiBagsCategories"] = true,
			},
		},
		["castbar"] = {
			["showPlayerIconTimer"] = true,
		},
		["cc"] = {
			["fontSizeLarge"] = 12,
			["fontSizeMedium"] = 12,
			["inviteSoundCS2"] = 0,
			["showTenthsExceptions"] = true,
		},
		["chat"] = {
			["channelShorteningMode"] = "manual",
			["channelSquareBrackets"] = false,
			["ctrlScrollToEdge"] = 0,
			["historyLimit"] = 128,
			["historyLimitEnabled"] = false,
		},
		["floating_text"] = {
			["healPlusX"] = -467,
		},
		["frame"] = {
			["combatIndicatorTimer"] = 0,
		},
		["group_frames"] = {
			["castbarEnabled"] = false,
		},
		["party_abilities"] = {
			["enabled"] = true,
		},
		["plates_auras"] = {
			["profiles"] = {
				["elvui"] = {
					["display"] = {
						["secondControl"] = false,
					},
				},
			},
		},
		["unit_outlines"] = {
			["enabled"] = false,
		},
	},
}
