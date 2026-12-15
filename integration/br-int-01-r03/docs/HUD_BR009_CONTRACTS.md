# Contratos de integração P09 CORE

| Componente | Origem | Comportamento |
|---|---|---|
| Perfil | BR_Inventory / PresentationRules.inventory, progress | XP, nível, créditos, descobertas, equipamento único |
| Equipar | BR_InventoryAction("equip", id) | intenção validada pelo servidor; não concede poderes |
| Seleção | BR_SelectedKey | destaque do slot |
| Aplicação e combinação | BR_AppliedKey / BR_AppliedCount / PresentationRules.components | estado confirmado, combinação canônica |
| Recarga | BR_ReadyAt + Workspace:GetServerTimeNow() | tempo da bancada, não um cooldown por poder inventado |
| Estado em teste | Cube_<UserId>.Anchored / BR_RecipeKey | indicação de experimento ativo apenas quando cubo não ancorado e receita coincide |
| Navegação | BR_LocalInventoryToggle / BR_LocalGuideToggle / BR_LocalMenuOpen | conserva mecanismos anteriores |
| Preferências | BR_InventoryAction("preference", "quality" / "reducedMotion", valor) | contrato existente, não altera física |
| Bloqueio | BR_DuelMode, BR_DuelResultUntil, BR_Ragdoll | HUD recolhida durante fila, partida, resultado e ragdoll |
| Região | WorldConfig.ZONES | coordenadas P09 preservadas |
| Avatar | Players:GetUserThumbnailAsync | miniatura nativa, sem identidade inventada |
| Imagens | ART008_R3_Images | seis chaves canônicas + Logo opcional; sem IDs fictícios |

## Teste técnico necessário (lote 010)
- Testar 1280x720, 1920x1080, 844x390, 390x844, dispositivos com recorte; confirmar toque, orientação, safe area e controle nativo.
- Testar todas as combinações e slots, seleção/equipamento bloqueado, ativação, recarga, perfil pendente, respawn, ragdoll.
- Abrir inventário, progressão, guia, menu, qualidade e movimento reduzido. Confirmar que o HUD não se sobrepõe ao placar 1x1.
- Conferir os IDs reais previamente registrados, permissões e moderação do Roblox. Validar transparência e tamanho dos PNGs.
- Medir FPS, memória e legibilidade com a geometria do quarteirão 008 em uma cópia de QA após importação. Não publicar nem alterar scripts de servidor.
