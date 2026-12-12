# P09A — Jogabilidade e compatibilidade
Base: 4c1e2e619d17d97c6f01d8ac6367c01ed227a05d. [CI P08 nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/49000008060) aprovada. P09A é independente da branch dev/p09-polish.

## Auditoria de input
O Roblox documenta I/O e scroll para zoom; WASD/setas, Space, analógicos, câmera, touch e pinch são nativos. Esc/Start, F9/F11/F12/PrintScreen, chat /, lista Tab, mochila ` e números, Backspace, Shift e navegação de UI (barra invertida/Select, R2, D-pad/analógico) não são interceptados. L1/R1 de ferramentas e R2 nativo ficam livres. Inventário B, Menu M, Qualidade K, E/F/R para laboratório, Q/G/L para PvP. Gamepad X (interação e ataque apenas em partida), Y (ativação e troca de poder apenas em partida); saída por botão selecionável, sem forfeit global por ButtonB. Não há substituição de PlayerModule, CameraModule, CoreGui, nem binding CAS de prioridade ou alteração de IAS. InputBegan respeita gameProcessed e caixa de texto. InputAudit.client.luau apenas imprime diagnóstico de CAS/PlayerModule/CameraModule/IAS no Studio. Inspeção dos bindings efetivos e Controller Emulator pendentes.

## Interação e guia
- ControlConfig centraliza chaves e política pura de visibilidade/objetivo. Núcleos têm identificação colorida e textual, bancada numerada com DisplayName, BR_OwnerUserId e BR_StationIndex nos objetos. Guias locais ocultam sinais de ativar/reset de outras bancadas. Prompts dos próprios objetos usam estilo nativo, ClickablePrompt, OnePerButton, alcances de 7 studs (núcleos/bancadas), terminal 9, impacto até 9 e portal até 10. Bumper preserva alcance de contato original. Sem alterações nos colisores, posições, forças ou dimensões.
- Filtragem local por dono, seleção aplicável, count, modal e combate; reset disponível quando há seleção/aplicação. No servidor, validação de personagem vivo, raiz não ancorada, alvo ancorado pertencente ao mundo, prompt habilitado e com pai esperado, alcance fixo, proprietário, cooldown/rate e perfil pronto. Serviços de terminal, impactos e arena também verificam estado e alcance; regras de recompensas permanecem inalteradas. Não introduz monitor de movimento/anti-cheat geral (P09 futura).
- Cinco marcos no estado autoritativo da bancada: extração, aplicação, ativação simples, aplicação da segunda propriedade, ativação da combinação. Combinação ativada antecipadamente após a primeira aplicação pode concluir o fluxo. O guia usa BR_TutorialStep, BR_SelectedKey, BR_SelectedApplicable e BR_RecipeKey; escolhe fonte distinta, recupera objetivo após reset, informa recarga e adapta texto a PreferredInput. Não concede recompensa extra. Estado de tutorial é de sessão; quem já tem combined_activation inicia com guia oculto e pode reabrir. Sem alteração do esquema de persistência.
- Navegação própria Menu/Pesquisa/Guia, CoreUISafeInsets e ClipToDeviceSafeArea, botões com altura 44, seleção gamepad e inventário abaixo da barra. Feedback textual/cor/VFX existente e confirmação de reset. Nenhuma nova entrada remota. Nenhuma câmera cinematográfica ou rework visual geral nesta etapa.

## Evidência
43 asserts de gameplay_native com gameplay_mock em Lua 5.4 local via biblioteca do sistema, hashes de ControlConfig/teste/adapter idênticos ao GitHub. 32/32 fontes do instalador confrontadas com o repositório (20 scripts P08 idênticos por blob e instalador aprovado, 12 adicionados/modificados por leitura), 24 módulos, 51 referências resolvidas. Zero bindings diretos de I/O nos scripts cliente, zero IDs numéricos de assets, LIVE_ENABLED=false. Regressão de InventoryService atualizada para testar terminal desabilitado, não ancorado e distância de 10 studs; não reexecutada localmente. Native Luau compile/analyze, Rojo e suites cumulativas na CI desativada. Não executou Roblox Studio, não avaliou FPS, render, layout ou entrada real. Compatibilidade projetada, não homologada. Nenhum acesso real de dados, merge, publicação, Codex ou gasto.

## Documentação oficial consultada
- https://create.roblox.com/docs/input
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/includes/default-bindings.md
- https://create.roblox.com/docs/input/input-action-system
- https://create.roblox.com/docs/input/gamepad
- https://create.roblox.com/docs/reference/engine/classes/ContextActionService
- https://create.roblox.com/docs/reference/engine/classes/ProximityPrompt
- https://create.roblox.com/docs/reference/engine/classes/ScreenGui
- https://create.roblox.com/docs/scripting/security/client-server-boundary
