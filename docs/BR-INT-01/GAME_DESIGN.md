# Proposta de conteúdo e masterplan funcional (para ratificação da direção)
Preservar identidade 80/20. Referência de planejamento 1536x1536, X/Z aproximadamente ±768; extensão não é medida de área já jogável. Núcleo Volt Plaza + BR008 integrado ao centro urbano; Research District e Training Grounds conectados por terreno e ruas, Commercial District com interiores aprovados, Industrial Sector, Neon Gardens, costa/canais, Gravity District e Apex Citadel como áreas especiais por etapas. Pontes somente sobre água/desnível real. PvP isolado; portais não substituem a conexão dos bairros principais.

## Âncoras de implantação propostas, não homologadas
Usar a geometria existente como fonte. BR008 local X[-56,88], Z[-112,80], spawn [0,2,-8]. Em uma cópia baseada na Alpha02, candidato de transformação (0,+12,-340), yaw 0, gera X[-56,88], Z[-452,-260], spawn [0,14,-348]. É hipótese a verificar contra altura real de pisos, volumes, terreno, zona de spawn, entradas e circulação; nunca aplicar automaticamente ao jogo. Lab (0,0) piso16 e treino (-160,-112) piso16 são âncoras confirmadas da Alpha02; manter se viável ou migrar todas as dependências. Conectar BR008 ao LAB por avenida contínua, com transição de altura e acesso ao treino, não por pontes suspensas. Centro urbano principal e bairros residenciais/comércio devem ter rotas alternativas. Setor industrial/Neon Gardens nas laterais, APEX/Gravity especiais em posição a definir por levantamento de ocupação e referência aprovada. Arena atual (-160,32) precisa de acesso restrito e isolamento físico ou área reservada; qualquer alteração requer migração e testes. Não atribuir coordenadas definitivas aos distritos sem verificar geometria e escala.

## Anomaly Crystals — sistema de coleção proposto
Não confundir com propriedades extraídas de máquinas. Cristais são colecionáveis de exploração; utilizar geometria de cristal aprovada quando compatível, sem alterar ícones de poderes. Novos modelos/raridades visuais precisam de aprovação. Spawns em pontos cadastrados, fora de áreas PvP/portas/pisos perigosos. Servidor escolhe raridade e posição entre locais validados, cria identificador único e janela de disponibilidade. Coleta por prompt/proximidade e estado válido; servidor valida distância, zona, disponibilidade e identidade, marca coletado antes da recompensa, rate limit e deduplicação. Destruir/desativar instância somente após transação em memória; não aceitar raridade/quantidade/XP do cliente. Respawn com relógio do servidor. Coleção no inventário em aba Discoveries; IDs estáveis. Proposta inicial de balanceamento para teste local: Common 70%, Rare 25%, Epic 5%; 1/3/8 Research Credits; 60–120 s por ponto, com variação. Valores não aprovados e ajustáveis; não monetizar chance de drop. Escolher coleta por jogador para não frustrar disputa casual; visibilidade local derivada de estado servidor. Sem persistência live: sessão em memória; persistência futura com migração/versionamento e testes. Não prometer salvamento entre servidores.

## Missões propostas
1. Welcome to Volt City — alcançar praça e laboratório (visita servidor).
2. First Extraction — extrair Elasticity pelo fluxo existente.
3. Energy in Motion — aplicar/ativar em bancada própria (evento servidor confirmado).
4. Anomaly Hunter — coletar 3 cristais distintos validados pelo servidor.
5. Beyond Sector Zero — descobrir 3 pontos de interesse em rotas abertas.
6. Breaking the Rules — realizar primeira combinação canônica.
7. Gravity Trial — completar percurso validado por checkpoints, quando área estiver pronta.
8. Apex Signal — pista secreta, desbloqueio de área futura somente se construída.
9. Arena Challenger — duelo opcional, não bloqueia progressão principal.
Registrar pré-requisitos, QuestId, evento de progresso, contagem, recompensa, estado e validação; não depender de botão de conclusão do cliente. XP/créditos a calibrar com ProgressionRules e catálogo já existente. Missões diárias só após persistência homologada. Não criar nova moeda sem decisão. Todos nomes/textos do jogador em inglês.

## Portais
Portal de exploração com destino registrado, distância e cooldown validados, estado sem duelo/ragdoll incompatível; retornar ao ponto seguro. PvP portal abre/aciona fila existente; ambos aceitos pelo servidor, ticket único, destino pronto, retorno ao sair/desconectar/terminar. Preservar 40x40 studs, pontuação e regras da base; sem atalhos que permitam abuso. Testar dentro do mesmo place local primeiro; não depender de TeleportService entre experiências publicadas nesta fase.
