# Auditoria P03 — 12/12/2026
Base dev/p02-combinations (e8e4480cb1d403376ace3c84b91303997bba784b). Desenvolvimento experimental paralelo, não aprovação do P01/P02.

## Implementação
- ImpactRules: regras numéricas, zona, cooldown, limites, perfis de receita.
- RagdollService: 14 juntas R15, raiz preservada, Motor6D e AnimationConstraint, BallSocket, limites de ângulo, restauração, rollback e colisões.
- KnockbackService: impulso por assembly deduplicado, massa validada, ownership durante ragdoll, limites de velocidade linear/angular.
- ImpactService: zona experimental Z 96–155, 4 pads (três efeitos + receita aplicada), bumper de contato, autorreação sem alvo externo; timer e recuperação na faixa verde Z 88. Proteção de spawn 3 s, imunidade 2 s após recuperação, frequência 0,25 s, máximo 8 simultâneos.
- Prototype e HUD integrados; módulos P02, Rojo e instaladores históricos preservados. Novo instalador 9 scripts/3 pastas; script de smoke de módulos separado.

## Verificações realmente executadas
Lua 5.4 disponível no ambiente de revisão (biblioteca liblua5.4.so.0 chamada por Python ctypes, sem instalar ferramentas no computador da usuária). Arquivos copiados integralmente para ambiente temporário e hashes de blobs Git comparados com leitura do GitHub:
- 37 assertions de receitas P02: aprovadas.
- 16 assertions de ciclo de efeitos P02: aprovadas.
- 63 assertions de política numérica P03: aprovadas.
- 22 assertions de ciclo R15/knockback P03: aprovadas.
Total 138, das quais 85 novas P03. Mocks e adaptação pontual de sintaxe Luau para Lua 5.4; não são execução do motor. Uma comparação numérica nos limites foi tolerada em 1e-9 por arredondamento.
- Conferência estática de estrutura, dependências e instalador por readback no GitHub; não equivale a compilação.
- Não executados: compiler Luau nativo, luau-analyze, Rojo build, smoke engine, física real, multiplayer, FPS, touch, Actions ou Open Cloud.

## Decisões e limitações
Os pads são testes voluntários do próprio avatar; nenhum ataque remoto, dano, PvP ou colisão deliberada com outro jogador. A receita vem de estado autoritativo; valores de avatar são distintos dos cubos. Antigravidade em avatar é impulso vertical limitado, não força sustentada. Elasticidade pode adicionar um único rebote condicionado a raycast descendente; a observabilidade depende do motor. Ragdoll 1,6–2 s; velocidade linear 55 studs/s e angular 14 rad/s em monitor 10 Hz, não teto contínuo; impulso total por ativação/rebote <=12000 (unidades Roblox), massa total <=500. Recovery reposiciona na faixa de teste, não é recuperação definitiva de PvP; posições podem coincidir para alguns usuários. P02 mantém teto de cubos independente.
R15 padrão esperado; nomes/topologia de rig real, APIs de AnimationConstraint, network ownership, acessórios/escala, colisões/constraints e mudança de estados dependem de Studio. Sem prova de estabilidade ou compatibilidade universal. Guardas de distância e zona não são anticheat de movimentação completo. Falhas de restauração tentam respawn normal quando aplicável. HUD ampliado precisa de teste em telas pequenas. Não há dano ou detecção de impactos genéricos em todo o mundo; somente pads/bumper desta zona. Os testes simulados não exercitam integralmente ImpactService, HUD ou bootstrap.
A CI permanece desativada e sem aprovação de faturamento. Consulte CI_ZERO_SPEND.md e TESTES_P03.md.
