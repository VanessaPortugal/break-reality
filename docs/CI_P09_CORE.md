# CI P09 CORE

Template: .github/workflows/p09-core-ci.yml.disabled. Revisão fixa: 49cafc6c3074034aa9e284e3947f9663fb33d6ef.
Não ativado nem disparado. Não alterar orçamento, secrets, publicação ou configuração de DataStore.
Apenas após confirmar franquia e bloqueio de gastos adicionais (R$0), e autorização explícita: disponibilizar workflow manual com BR_CI_APPROVED=true e input confirm_zero_spend=true. Não usar gatilho push/pull_request. Tools fixados Luau 0.700/Rojo 7.5.1; timeout 10 min; artifact BREAK_REALITY_P09_CORE.rbxlx (máx. 5 MiB, retenção 1 dia).
Etapas: compile Luau; análise estática de módulos puros; testes nativos; regressão cumulativa Lua 5.4 e três mocks novos; validação do instalador/árvore; build Rojo local; validação XML/streaming. Artefato não publicado.
Local: 199 verificações novas aprovadas via Lua 5.4 (adaptação mínima Luau). Não confundir com CI executado, compile nativo ou engine Roblox. Roteiro de Studio em TESTES_P09_CORE.md.
