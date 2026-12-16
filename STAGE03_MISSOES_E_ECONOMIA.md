# PLAY VOLTAGE! — BREAK REALITY
## BR-INT-01 R03 / Ordem de integração de missões e economia (Stage 03)
**Emissão:** 16/12/2026 | **Estado:** proposta técnica para execução em desenvolvimento, NÃO_IMPLEMENTADO / NÃO_HOMOLOGADO.  
**Escopo:** continuar Stage 02 e o catálogo R03 sem depender de uma nova importação de arte. Não é autorização para publicar, fazer merge, comprar, criar assets Roblox, migrar dados reais ou modificar catálogos aprovados.

## 1. Base e bloqueios
- Base técnica: [dev/br-int-01-r03](https://github.com/VanessaPortugal/break-reality/tree/dev/br-int-01-r03). Comparação com 829049ab595673bee0e592766ea753b936eee30e mostrou seis commits novos. Revalidar a ponta antes de editar qualquer código.
- [Registro pós-importação](https://github.com/VanessaPortugal/break-reality/blob/dev/br-int-01-r03/integration/br-int-01-r03/stage02/docs/POS_IMPORTACAO_BR008_2026-12-15.md): 18 IDs BR008 únicos aprovados nos metadados. Conversa de desenvolvimento de 15/12 informa biblioteca local com 18 modelos e 390 MeshParts validados em ServerStorage. Não repetir importação. Montagem/circulação e validação visual ainda aguardam evidência de Studio. Não entregar a Pietro até build integrada.
- [Stage 02](https://github.com/VanessaPortugal/break-reality/blob/dev/br-int-01-r03/integration/br-int-01-r03/stage02/LEIA_PRIMEIRO.md): 13 testes de domínio em LuaTeX, não compilador oficial Luau; validação Roblox pendente. Dois novos objetivos conectados na fonte; cinco legados. Cristais e portais possuem adaptadores sem ligação ao mundo.
- [Catálogo R03](https://github.com/VanessaPortugal/break-reality/blob/dev/br-int-01-r03/integration/br-int-01-r03/stage02/art/QUEST_CATALOG_R03.csv): 100 missões (30 A, 59 B, 11 C). Preservar IDs e valores originais.
- Manter P04/P05, ArenaService, Guard, progressão legada, HUD BR009 e arte BR001–009/R4. Respeitar conta corporativa e orçamento R$ 0. Não alterar a fonte em paralelo com o chat de desenvolvimento: a ordem é insumo para ele.

## 2. Experiência do jogador
O fio narrativo inicial é descobrir por que a realidade de Volt City está instável, tornar-se pesquisador e dominar combinações de propriedades físicas. A apresentação deve alternar descoberta, experimentação de objetos, exploração e coleção; não exigir apenas caminhar para pontos ou clicar em repetição.

Fluxo proposto: chegada à praça (Welcome to Volt City) → primeira extração → primeiro experimento → investigação do laboratório → combinação de propriedades → desafios criativos de bancada → coleção de cristais. Strange Signal abre curiosidade sobre APEX, mas não prometer acesso a rotas ou regiões inexistentes. Cada objetivo precisa ter feedback, progresso observável, conclusão real e recompensa única. Jogador pode explorar sem aceitar uma ordem rígida; missões que exigem pré-requisito aparecem disponíveis só quando o requisito existe. A interface interna permanece em inglês nesta etapa, com textos curtos, sem depender só de cor.

## 3. Entrega em ondas — 30 missões A
Não marcar nenhuma como jogável só por existir no CSV ou por passar teste isolado.

### Onda A1 — 7 candidatas com fonte conectada (82 RC)
- first_discovery, first_activation, explore_beacon, first_recipe, combined_activation: preservar exatamente as regras de ProgressionRules v1. Não pagar de novo por registrar a mesma missão no journal.
- story_research (Research Assistant): validar três chaves canônicas distintas de ativações reais, não cliques repetidos. Reutilizar ResearchDomainR03 e Inventory.activated.
- science_recipes (Formula Collector): contar as três receitas canônicas distintas registradas. Não confiar em dado informado pelo cliente.

Aceite: fluxo real de extração/ativação/receitas, progressos corretos, todas as recompensas uma vez, respawn sem reset indevido. Conferir as seis missões históricas a03_* que não estão nas 100 propostas. Elas constam de ProgressionRules/PersistenceRules; preservar registros, mapear equivalências e impedir pagamento duplo por objetivos equivalentes. Não alterar recompensa histórica de a03_duel retroativamente; não habilitar farm PvP.

### Onda A2 — 5 candidatas de coleção (47 RC de missões)
- crystal_hunter: três pontos distintos; crystal_spectrum: duas raridades; crystal_rare: primeiro Rare; crystal_epic: primeiro Epic; brq_065: quatro pontos distintos.
- Usar CollectibleR03.bind somente com âncoras reais, acessíveis, verificadas contra arte aprovada, distância e linha de visão. Identificador de ponto estável. Não criar cristal visual placeholder e declarar arte aprovada.
- Manter regra proposta da fonte: Common 70%, Rare 25%, Epic 5%, respectivamente 1/3/8 RC na coleta; cooldown 60–120 s por jogador/ponto, máximo de 20 coletas por sessão enquanto a extensão é temporária. RNG no servidor; cliente não envia raridade, token, quantidade ou recompensa. Visibilidade individual e coleta simultânea independentes; não remover um cristal global para todo servidor.
- Raridade rara/épica é missão opcional, nunca porta obrigatória para a história. brq_066 (ver A3) exibe coleção sem consumir espécimes.

Aceite: quatro pontos verdadeiramente distintos, callback server-side, anti-spam, respawn/reentrada no mesmo servidor, duas pessoas coletando o mesmo ponto sem roubar progresso; jogador pode avançar sem Epic.

### Onda A3 — 18 candidatas restantes (160 RC)
Registrar evento de mundo no servidor e ativar apenas depois das âncoras/mecânicas existirem.

**Exploração e narrativa (6):**
- story_welcome: visita real à praça + entrada laboratório; duas regiões de volume distintas.
- story_signal: duas balizas distintas e válidas; interação de proximidade, registrar conjunto de IDs.
- explore_sector: três POIs distintos acessíveis; catálogo de POIs de lançamento definido após inspeção.
- explore_market: visitar dois interiores comerciais realmente acessíveis BR008, não fachadas.
- explore_plaza: volume do monumento verdadeiro, atingir região de descoberta.
- brq_066: selecionar três espécies presentes em coleção legítima e confirmar exposição virtual sem consumo; só liberar quando o catálogo suportar três espécies, sem depender de uma raridade aleatória como condição de história.

**Ciência e treinamento (4):**
- science_elastic, science_antigravity, science_propulsion: cada uma requer ativação canônica da propriedade e acerto do alvo correspondente. Um evento de ativação sem acerto não conclui.
- trial_training: três impactos ambientais distintos em treino existente; reutilizar evento confiável do domínio P03, não premiar dano ou repetição.

**Bancada e desafios (8):**
- brq_047 Bounce Bank: dois defletores diferentes e receptor final no mesmo experimento.
- brq_048 Zero Gravity Delivery: cubo com Antigravity chega ao receptor suspenso antes do efeito expirar.
- brq_049 Newton’s Revenge: cubo com Propulsion atinge alvo móvel; contador de tentativas por rodada.
- brq_050 Chain Reaction: três sensores em ordem, pertencentes ao mesmo experimento.
- brq_051 The Gentle Landing: chegada à plataforma com velocidade final abaixo de limiar calibrado.
- brq_052 Perfect Ricochet: dois painéis distintos, acerto final na pista, receita válida.
- brq_077 Three in a Row: três impactos válidos consecutivos na sequência de alvos da sessão.
- brq_078 No Wasted Motion: completar percurso dentro de limite de ativações calibrado.

Reutilizar a bancada de objetos e seus limites, não inventar voo de avatar ou física global. Um experimento tem ID de tentativa emitido pelo servidor, jogador/estação proprietários, receita validada, deadline, ordem de sensores, estado final e reset seguro. Eventos de objetos estranhos à tentativa, duplicados, após expiração, de outro jogador ou de fora da pista são descartados. Limiares, janelas e dificuldade são valores de configuração a calibrar no Studio; não fingir que estão homologados.

## 4. Economia: separar XP, RC e cristais
- XP é progressão e nível; não é gasto. RC é saldo de jogo obtido por missões/coleção; não equivale a Robux, dinheiro, crédito de conta ou criptomoeda. Cristal é item colecionável, não moeda premium.
- Somatório nominal das 30 missões A: 1.080 XP e 289 RC (apenas prêmios das linhas, não inclui XP por descoberta/receitas, grants a03_* ou RC por coleta/troca; 7 + 5 + 18 acima). Esse total não representa recompensa garantida de lançamento.
- Lista de preços atualmente candidata em ResearchDomainR03: neon_pulse 45 RC, amethyst_core 80 RC, holographic_display 90 RC, cherry_blossom 120 RC, golden_resonance 150 RC, void_emperor 250 RC. São preços de teste, não itens liberados; a nomenclatura e implementação visual precisam corresponder aos cosméticos aprovados. Não adquirir peça nova, copiar arte existente, inventar asset ID ou criar vantagem competitiva. 45 RC = 15,6% do somatório nominal A; 250 RC = 86,5%. Avaliar curva de aquisição em playtest, não preço com dinheiro real.
- Loja proposta: personalização visual de cubos/efeitos e expositor, somente itens sem vantagem física. Nenhum bônus de XP, velocidade, dano, força, chance ou vantagem na arena.
- Compra verifica item/allowlist/preço/saldo no servidor. Deduzir uma vez e conceder propriedade atomicamente; equipar só o que possui. Nenhum saldo ou preço vindo do cliente. Compra de item já adquirido não cobra novamente. Trocas de cristal mantêm pelo menos um espécime de cada raridade e usam tabela de valores validada; não liberar até persistência.
- Mostrar saldo RC, histórico básico de obtenção/gasto e propriedade dos itens. Sem loja ativa enquanto a extensão v2 estiver marcada sessionOnly; durante teste local, avisar “Test session — progress is not saved”. Não prometer persistência inexistente.

## 5. Persistência — gate obrigatório antes de gastar
Atualmente ResearchSessionR03 mantém extensão em memória; reinício perde estado; PersistenceRules mantém BR_Profiles_v1 e LIVE_ENABLED=false. Não gravar saldo derivado no v1: seu validador exige crédito obtido monotonicamente e deriva recompensas dos IDs conhecidos, não aceita gasto.
- Definir novo schema versionado de extensão, com legado preservado, revision, ledger de prêmios e compras, coleção, troca e propriedade/equipamento; fatos derivados reconciláveis. Não confundir versão do envelope P08 com a versão da extensão R03.
- Fazer migração somente em fixture/cópia isolada (sem dados live). Confirmar idempotência, carregamento de perfil antigo sem perdas, concorrência/lease, retry sem duplicações, falha de salvamento sem débito, reentrada noutro servidor, ordem de eventos e rollback seguro. Validação inconsistente falha fechada, nunca zera perfil por conveniência.
- Resolver crescimento do ledger e cap de 20 coletas: manter o cap temporário da Stage 02 até projetar quota persistente adequada (não redefinir arbitrariamente para facilitar farm); não liberar resets recorrentes sem regra UTC e teste. Não introduzir novos DataStores live sem autorização específica posterior.

## 6. Ordem de trabalho para o chat de desenvolvimento durante o plantão
1. Preservar a cópia local e o código mais recente, identificar commit base; confirmar que nenhum outro processo altera as mesmas fontes.
2. Trabalhar em candidato reversível: domain/eventos de missão, testes puros para A1, A2, A3, journal com estados LOCKED/AVAILABLE/COMPLETED e progresso de verdade; nenhuma cena falsa. Centralizar recompensas no catálogo; catalogar compatibilidade a03_*.
3. Implementar os contratos de eventos da A3 como funções server-only e testes com fixtures, sem ligar objetivos a partes não confirmadas. Alterar arquivos de desenvolvimento só nesse chat, não em duas frentes.
4. Preparar testes de economia/persistência isolada. Loja continua bloqueada, sem remote de compra acessível. Sem expandir 59 B/11 C nesta etapa.
5. Produzir candidato local só depois de receber a evidência de montagem do arquivo R03 local e verificar BR008/HUD BR009. Compilar oficialmente se disponível; distinguir compilação, teste unitário, teste de motor e aprovação.
6. Quando a fundadora estiver no computador: abrir a cópia recuperada, executar apenas o preparador indicado pelo desenvolvimento (se já não executado), conferir saída e usar F5. Registrar resultado/erros, não repetir o importador. O chat de desenvolvimento deve dar um passo por vez, sem exigir ações manuais durante plantão.

## 7. QA e critérios de aceite
| Caso | Evidência exigida |
|---|---|
| QA-M01 | Cada ID único e recompensa corresponde ao CSV; repetição não paga novamente; a03_* preservados. |
| QA-M02 | Alterar atributos/clientes, spam, distância inválida, alvo alheio, token repetido e sequência errada não dão prêmios. |
| QA-M03 | Progresso parcial, cancelamento, expiração e recomeço legítimos; tentativas isoladas de dois jogadores. |
| QA-M04 | Locais/rotas e quatro cristais realmente acessíveis; jogador não atravessa pisos/pontes nem fica preso. |
| QA-M05 | Journal inglês legível no celular e desktop; fecha ao abrir menus incompatíveis; HUD original, ícones e controles preservados. |
| QA-E01 | XP separado, saldo não negativo, preço do servidor, compra repetida sem cobrança, insuficiência, item não autorizado. |
| QA-E02 | Falha de gravação, reconexão, reinício, concorrência e migração em fixture não destroem nem duplicam patrimônio. |
| QA-E03 | Loja bloqueada no modo sessionOnly e ausência de vantagem no PvP. |
| QA-B01 | Luau oficial e Roblox Studio: logs, F5 + evidência de missão real; sem declarar PASS se não executado. |
| QA-B02 | Screenshots/vídeo da construção, circulação, HUD e fluxo de partida; FPS e compatibilidade no PC fraco e celular. Multiplayer/PvP somente após ambiente autorizado e teste real. |

**Resultado esperado durante plantão:** código/contratos/testes preparados em candidato reversível no desenvolvimento, relatório explícito do que mudou e do que não foi executado; nenhuma ação obrigatória de Studio. Este documento não atesta nenhuma nova implementação nem é homologação.