# BREAK REALITY — Quest & Rewards R02
15/12/2026 | Proposta para balanceamento e implementação incremental; não implementada. Todos os textos visíveis ao jogador em inglês. Preservar os IDs legados e recompensas existentes. XP e Research Credits (mesma moeda Credits existente, não outra moeda); recompensas cosméticas novas dependem de arte aprovada. Fases A = próxima QA integrada quando dependências disponíveis; B = expansão das áreas e conteúdo; C = recorrência somente após persistência homologada. Não vincular progresso principal ao PvP. Não usar Robux, caixas pagas, vendas ou DataStore real.

| ID | Fase | Categoria | Missão | Objetivo confirmado pelo servidor | XP | Credits | Extra / dependência |
|---|---|---|---|---|---:|---:|---|
| first_discovery | A | Core | First Extraction | Primeira propriedade descoberta | 20 | 5 | Legado; +15 XP por descoberta conforme regra existente |
| first_activation | A | Core | First Experiment | Primeira ativação válida | 40 | 10 | Legado; Antigravity |
| explore_beacon | A | Core | Lab Discovery | Interagir com terminal existente | 35 | 10 | Legado; Propulsion |
| first_recipe | A | Core | Breaking the Rules | Registrar primeira receita | 50 | 15 | Legado; +25 XP por receita conforme regra existente |
| combined_activation | A | Core | Reality Breaker | Ativar combinação válida | 60 | 20 | Legado |
| story_welcome | A | Story | Welcome to Volt City | Visitar praça e entrada do laboratório | 25 | 5 | Guia contextual |
| story_signal | A | Story | Strange Signal | Examinar 2 balizas distintas | 30 | 8 | Balizas e rotas cadastradas |
| story_research | A | Story | Research Assistant | Validar 3 experimentos distintos | 40 | 10 | Título Research Assistant |
| story_power | B | Story | Power Outage | Reativar 3 nós industriais em ordem | 60 | 15 | Industrial e consoles funcionais |
| story_gravity | B | Story | Gravity Crisis | Estabilizar 3 anomalias por interação | 75 | 20 | Gravity District |
| story_apex | B | Story | Apex Signal | Decodificar 3 terminais secretos | 90 | 25 | APEX e pistas |
| story_rift | B | Story | The Reality Rift | Completar cadeia Power/Gravity/Apex e desafio final | 120 | 35 | Título Rift Explorer; área construída |
| explore_sector | A | Exploration | Beyond Sector Zero | Descobrir 3 POIs únicos | 25 | 6 | Mapa aberto |
| explore_market | A | Exploration | City Lights | Visitar 2 interiores comerciais acessíveis | 20 | 5 | BR008 |
| explore_plaza | A | Exploration | Crystal Landmark | Descobrir monumento da praça | 15 | 4 | Monumento real |
| explore_gardens | B | Exploration | Neon Gardens | Encontrar 3 pontos do parque | 35 | 8 | Parque |
| explore_coast | B | Exploration | Coastal Route | Atravessar 4 checkpoints costeiros | 35 | 8 | Costa |
| explore_roof | B | Exploration | Above the City | Alcançar 2 mirantes acessíveis | 40 | 10 | Rotas verticais seguras |
| explore_underground | B | Exploration | Beneath Volt City | Encontrar entrada e 3 POIs subterrâneos | 55 | 15 | Underground |
| explore_cartographer | B | Exploration | City Cartographer | Descobrir todos os POIs do catálogo lançado | 80 | 20 | Título Cartographer |
| science_elastic | A | Science | Elasticity Lab | Validar ativação e alvo de Elasticity | 30 | 8 | Alvo físico validado |
| science_antigravity | A | Science | Gravity Lab | Validar ativação e alvo de Antigravity | 30 | 8 | Alvo físico validado |
| science_propulsion | A | Science | Momentum Lab | Validar ativação e alvo de Propulsion | 30 | 8 | Alvo físico validado |
| science_recipes | A | Science | Formula Collector | Registrar 3 receitas canônicas | 45 | 12 | Catálogo existente |
| science_precision | B | Science | Precision Engineer | Acertar 3 alvos distintos de bancada | 55 | 15 | Instrumentação server-side |
| science_master | B | Science | Master of Physics | Completar os 3 labs e Precision Engineer | 80 | 20 | Título Physicist |
| crystal_hunter | A | Collection | Anomaly Hunter | Coletar 3 cristais de pontos diferentes | 25 | 6 | Coleção |
| crystal_spectrum | A | Collection | Crystal Spectrum | Registrar 2 raridades distintas | 35 | 10 | Common/Rare/Epic |
| crystal_rare | A | Collection | Rare Discovery | Registrar primeiro Rare | 30 | 8 | Badge interno de coleção |
| crystal_epic | A | Collection | Epic Resonance | Registrar primeiro Epic | 50 | 15 | Título Crystal Seeker |
| crystal_atlas | B | Collection | Crystal Atlas | Coletar cristais de 5 distritos distintos | 70 | 20 | Coleção por região |
| trial_training | A | Challenge | Impact Training | Completar 3 impactos ambientais distintos | 30 | 8 | Treino e recuperação existentes |
| trial_gravity | B | Challenge | Gravity Trial | Percurso ordenado de 5 checkpoints | 50 | 12 | Desafio construído; não presumir voo de avatar |
| trial_speed | B | Challenge | Velocity Circuit | Percorrer 6 checkpoints em rota legítima | 50 | 12 | Tempo calibrado após playtest |
| trial_arena | B | Challenge | Arena Challenger | Completar duelo 1v1 válido | 0 | 0 | Título opcional; sem vantagem ou farm PvP, validar regras existentes |
| daily_explore | C | Daily | Daily Discovery | Visitar 3 POIs válidos distintos por dia | 20 | 5 | Uma recompensa por dia UTC |
| daily_collect | C | Daily | Daily Resonance | Coletar 5 pontos distintos por dia | 20 | 5 | Uma recompensa por dia UTC |
| daily_science | C | Daily | Daily Experiment | Ativar 2 receitas distintas por dia | 25 | 6 | Uma recompensa por dia UTC |
| weekly_explore | C | Weekly | Frontier Survey | Visitar 6 POIs distintos durante a semana | 60 | 15 | Uma recompensa por semana UTC |
| weekly_science | C | Weekly | Reality Research | Completar 5 experimentos distintos na semana | 75 | 20 | Uma recompensa por semana UTC |

## Regras de economia e implementação
- 40 missões (5 legadas, 30 novas únicas e 5 recorrentes). A é um conjunto candidato, não obrigação de disponibilizar conteúdo sem dependências; marcar bloqueios e nunca oferecer objetivos impossíveis. B depende da expansão e C não entra em QA antes de persistência adequada.
- 5 recompensas legadas preservadas inclusive desbloqueios; os +15 XP por propriedade e +25 XP por receita permanecem contabilizados pelo núcleo. Não conceder uma segunda recompensa pelo mesmo marco ao migrar. Valores novos são parâmetros de teste, não aprovados definitivamente; manter nível atual de 100 XP por nível até simulação e playtest. Não introduzir moeda nova.
- Recompensas: XP, créditos, coleção, títulos internos, cosméticos (trails, aura, skins de cubo, placas e efeitos visuais) somente quando arte/UX aprovadas; sem vantagem competitiva. Sem loja funcional ou gastos de créditos até existir ledger de débitos, preços e fluxo aprovados. Badges externos não autorizados.
- Cristais: Common/Rare/Epic 70/25/5%, 1/3/8 créditos, respawn candidato 60–120s; coleta individual, servidor sorteia e valida, ponto por jogador, token de spawn, distância, estado, zona, cooldown; limite inicial de 20 coletas recompensadas por jogador/sessão de QA, sem reinício de limite por respawn. Coleta não compra poder. Recorrência só depois de validar economia e persistência; evitar obrigação diária e punição por ausência.
- ProgressionRules/PersistenceRules hoje v1 verificam xp/credits por ledger de cinco desafios; introduzir versão explícita de perfil, migração sem apagar, ledger bounded de claims e counters, idempotência de evento/quest/época, validação de snapshot, compatibilidade BR_Inventory e UI, teste de perfil antigo, duplicação/replay/concorrência, falha de gravação, saldo/XP coerentes. Testar somente em memória. Nenhum DataStore real, nenhum remoting de valores de recompensa do cliente.
- Estados LOCKED/AVAILABLE/ACTIVE/COMPLETED/CLAIMED; progresso só por evento real do servidor (visita, terminal, ativação, alvo, checkpoint, coleta, resultado). Concessão atômica e única. UI com diário de missões, objetivo rastreado, indicação de recompensa, feedback de coleta e coleção, safe areas, controles PC/touch. Nenhuma tarefa visível sem geometria, interações e regra disponíveis.
- QA: cada missão exige teste feliz, pré-requisito, duplicação, evento falso, respawn, reentrada, multiplayer concorrente quando disponível; medir economia por sessão, tempo de conclusão, falhas e FPS. Não prometer conclusão, drop, título ou persistência antes de validação.
