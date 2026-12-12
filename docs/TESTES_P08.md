# P08 — Roteiro de aceite e isolamento

Use Baseplate local nova; execute tools/INSTALL_P08.luau em edição e tools/TEST_P08.luau (23 módulos, perfil sintético); depois Play R15. Não habilite Studio Access to API Services. Não publique. D.LIVE_ENABLED=false; fora do Studio o protótipo bloqueia entrada. MemoryProfileStore é isolado por servidor e reinicia quando este termina. CI usa exclusivamente mocks.

| ID | Caso | Critério esperado |
|---|---|---|
| 01 | Install/smoke edit | 29 scripts, 23 módulos, teste de export/rejoin sintético |
| 02 | Entrar em Play R15 | Perfil inicialmente bloqueado; BR_Inventory após carga |
| 03 | Perfil ausente/atrasado | Sem extração, recompensa, equipagem, impacto ou fila até readiness |
| 04 | Descobrir 3 propriedades | Ledger e XP originais |
| 05 | Receitas e 5 desafios | Recompensas únicas, máximo inicial 325 XP/60 créditos/nível 4 |
| 06 | Menu e K | Qualidade baixa/média/alta e movimento reduzido via intenção válida |
| 07 | Ações remotas inválidas | XP, créditos, grants, alvo extra e valores inválidos não alteram perfil |
| 08 | Dois clientes | Dados separados e PvP mantém kit gratuito |
| 09 | Autosave | Intervalo e status, sem requisição por descoberta |
| 10 | Desconectar/reconectar no mesmo servidor simulado | Perfil e preferências restaurados, recompensa não repetida |
| 11 | Simular falha antes/depois de commit | Sem default em falha; último checkpoint intacto |
| 12 | Concorrência A/B e expiração | Novo token só assume após liberação/expiry; escrita antiga recusada |
| 13 | Migração v1/futuro/corrompido | Migração conhecida; versões inválidas preservadas sem sobrescrever |
| 14 | Saída durante load em voo | Sem gameplay; recuperação apenas do token original |
| 15 | Encerrar servidor | BindToClose com limite de 25s e finalização de perfis |
| 16 | Falha duradoura/crash | Último checkpoint confirmado permanece; perdas recentes possíveis |
| 17 | Ragdoll/arena/respawn e reset | Mecânicas anteriores intactas, seleção reinicia, ledger não |
| 18 | Regressão P01–P07 mobile/PC | Sem alteração de física, render, navegação ou interface |
| 19 | Futuro teste nativo autorizado em universo separado | Rate limit, latência e budgets reais; jamais com perfis reais |
| 20 | Futuro teste multi-servidor isolado | Validar lease e relógios com DataStore real, sem produção |

Os casos 11–15 foram simulados offline, não no Studio. Testes Studio/serviço real pendentes. Não há garantia de salvamento em crash. Não acessar registros reais para validar.
