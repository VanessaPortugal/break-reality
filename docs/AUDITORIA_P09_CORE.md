# BREAK REALITY | P09 Core Hardening

Base autorizada: P09A `76b1e0654b166db0da9829a2b31663228dadedfc`.
Revisão técnica: `49cafc6c3074034aa9e284e3947f9663fb33d6ef`.

## Escopo e preservação
A P09B não apareceu na listagem de branches. A dev/p09-polish foi inspecionada e apenas SecurityRules e ActionGuard foram reutilizados/adaptados. Não foi aplicada a estética anterior nem antecipada a nova. WorldConfig, WorldPlan, receitas, progressão, regras da arena, física, RagdollService, persistência e controles P09A permanecem como base. Duelos continuam 1x1, 40x40, até três rounds, dois pontos para vencer e seis poderes gratuitos.

## Segurança e ciclo
- ActionGuard observa movimento no servidor a 4 Hz, valida finitude e crédito de deslocamento. Bloqueia ações suspeitas; só reposiciona anomalias persistentes fora da competição, com base terrestre recente. Não bane. Lacunas de observação e quedas são tratadas conservadoramente. Ragdoll/impactos legítimos e teletransportes autorizados usam estados do servidor e rebase. Não é prova de ausência de exploits; ajuste em latência real obrigatório.
- InteractionRegistry registra prompts/partes exatos, proprietário e distância; valida personagem vivo, ancoragem e pertencimento ao mundo. Limpeza por destruição. Autoridade da receita, recompensa e cooldown continua no servidor.
- ArenaService reserva dois jogadores elegíveis, usa ticket de sessão e fase de preparação de até 8 s; solicita streaming antecipado (melhor esforço, até 4 s por solicitação), limita solicitações simultâneas por jogador e revalida antes de mover. Cancelar antes da entrada não teletransporta. Um duelo por servidor. Resultados mostram placar sob a perspectiva de cada participante. Restauração de grupos físicos, ragdoll, desconexão e retorno testados por mock. Solicitações atrasadas não valem para outro duelo.
- Bootstrap mantém oito bancadas com FIFO e liberação na saída. Cubos com autoridade física do servidor e limites de velocidade/finitude. Ações de laboratório, inventário e impacto não conflitam com fila/duelo.
- Perfil individual mantém regras e exclusão de sessão da P09A; nenhum novo sistema de recompensas ou monetização. Studio usa memória isolada. LIVE_ENABLED=false continua obrigatório; fora do Studio o bloqueio impede acesso normal até decisão explícita de release. Servidores públicos/privados reais não foram criados.
- Streaming configurado no projeto Rojo (64/256), e instalador tenta configurar Workspace em Edit mode. Estrutura base e arena são persistentes; modelos decorativos atômicos. Guia do tutorial usa chave de receita replicada, não depende de cubo carregado. Conexões de gráficos/arena e registro de interações recebem limpeza adicional. Não representa medição de memória/FPS.

## Evidência
Executado localmente em Lua 5.4 via biblioteca do sistema, com adaptadores mínimos de sintaxe Luau para os mocks: core_mock 157; core_guard_mock 16; core_arena_mock 26; total 199 verificações aprovadas. Blobs dos módulos/testes efetivamente executados conferidos com GitHub; ArenaService final 4104989a6274ac41f79dfd867b0f9a561bd24fe3 retestado.
Mocks da arena usam três jogadores sintéticos, eventos, relógio e física/ragdoll simulados. Não são execução real do motor. RegionService tem políticas puras testadas e smoke de importação preparado, mas o ciclo de montagem real ainda não foi executado. CI nativo Luau, análise de tipos, regressão cumulativa, Rojo e Studio não executados nesta etapa. 
39 scripts no instalador (31 módulos); nenhuma publicação, merge, DataStore real, execução de Actions ou serviço pago. Próximo gate: checklist do Pietro, CI sob confirmação de custo zero, ART008 em revisão separada.

## Referências oficiais
- https://create.roblox.com/docs/scripting/security/security-tactics
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/workspace/streaming
- https://create.roblox.com/docs/physics/network-ownership
- https://create.roblox.com/docs/reference/engine/classes/Player#RequestStreamAroundAsync
- https://create.roblox.com/docs/studio/testing-modes
