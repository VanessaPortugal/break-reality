# P06 — Testes e aceite no Studio

Antes: validar CI autorizada. Em Baseplate local nova, executar tools/INSTALL_P06.luau na Command Bar (edição), depois tools/TEST_P06.luau. Abrir Play R15; o mundo é gerado em runtime. Não publicar.

| ID | Procedimento | Critério esperado (pendente no motor) |
|---|---|---|
| 01 | Instalar e carregar módulos | 21 scripts, 16 módulos; smoke sem erros |
| 02 | Play e inspeção da árvore | BR_Prototype/SectorZero com Structure e Visual; apenas um mundo |
| 03 | Verificar planta, pivôs e BR_NominalSize | Lab 96×96 Y16; Spawn 64×48 Y12; Training 96×96 Y16; modelos respeitam referência técnica |
| 04 | Caminhar spawn–lab–training nos dois sentidos | Pontes contínuas, sem frestas, degraus involuntários ou bloqueios |
| 05 | Inspecionar decoração | Anchored, CanCollide=false, CanTouch=false, CanQuery=false |
| 06 | Testar grupos de guarda-corpos | Protegem circulação normal, não interceptam cubos, ragdolls ou duelistas |
| 07 | Oito jogadores/estações | Quatro por fileira, prompts e propriedade individual corretos |
| 08 | E/F/R e seis receitas em ambas as fileiras | Aplicação, ativação, reset e trajetórias espelhadas sem interceptação decorativa |
| 09 | Verificar BR_VisualKey/BR_RecipeKey/BR_EffectPulse | Contratos de atributos e sinais de efeito preservados |
| 10 | Sair com cubo da pista/ilha | Recuperação do cubo sem duplicação |
| 11 | Investigar terminal de exploração | Distância autoritativa e recompensa única; inventário permanece individual |
| 12 | Ativar quatro pads e bumper de treino | Zona P03, proteção externa, limites e restauração corretos |
| 13 | Cair da ilha fora de combate | Retorno ao spawn, velocidade zerada e progressão preservada |
| 14 | Cair no duelo/impacto | Recuperação específica e pontuação P03/P04 não interceptadas pelo mundo |
| 15 | Dois clientes via portal | Arena 40×40, kit gratuito, 90 s, melhor de três, pontuação por saída e retorno ao spawn |
| 16 | Tentar acessar regiões futuras | Não há ponte/ilha navegável habilitada |
| 17 | K/toque, alternar baixo/normal | Somente detalhes/luzes locais mudam; sinalização essencial continua |
| 18 | Inspecionar BaseParts em sessão com 8 jogadores | Contagem de peças estáticas reais ≤800; orçamento registrado |
| 19 | R15 mobile e PC modestos, 2+ clientes | Registrar FPS, memória, latência e legibilidade; não presumir metas atingidas |
| 20 | Regressão P01–P05 | Executar roteiros anteriores, incluindo segurança e progressão sem persistência |

Automação offline: tests/world_native.luau (499 asserts verificados pela adaptação Lua 5.4); tests/world_mock.lua; physics_mock.lua (19 verificações locais); demais regressões no template da CI. A CI nativa P06 permanece pendente.
