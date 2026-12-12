# P08 — Persistência | Auditoria técnica

Data: 12/12/2026. Base exata: 72ca0fee80ec793419517ab8d835dec09b4b74c8. [CI P07 nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/48995398539) aprovada. Não certifica P08.

## Arquitetura e isolamento
- PersistenceRules: envelope v2 e migração explícita do export v1 da P05, esquema do perfil v1 intacto, validação dos campos e do ledger de recompensas. Propriedades, receitas, desafios, XP e créditos são validados sem truncar ou substituir registros inválidos. Nível é derivado de XP pela ProgressionRules original. Preferências quality e reducedMotion são dados cosméticos. Equipagem é resetada no início da sessão, como P05.
- ProfileSession: adapter puro com UpdateAsync, relógio e orçamento injetáveis. Aquisição, gravação e liberação atômicas por chave. Token exclusivo, geração e sequência monotônica. Rejeita sessão expirada, versão futura, snapshots inválidos, redução de XP/créditos e perda de ledger. Nunca cria perfil vazio em caso de erro de armazenamento. Em recuperação de aquisição incerta, só aceita o token ainda proprietário.
- MemoryProfileStore: backend in-memory, cópias destacadas, falhas antes/depois de commit e replay de transform. Studio SEMPRE usa memória isolada por instância de servidor, mesmo se API Services estiver habilitado. Dados simulados não sobrevivem à reinicialização completa do servidor Studio.
- PersistenceService: integração nativa DataStoreService:GetDataStore("BR_Profiles_v1") e UpdateAsync, somente no caminho de ambiente real autorizado. D.LIVE_ENABLED=false no código entregue; ambiente fora do Studio recusa entrada sem tocar o serviço nativo. Não alterar gate nem habilitar acesso API em experiência real sem autorização e validação.
- Autosave/renovação 60–68s, lease 180s, janela preventiva 20s, nova tentativa autosave 10s. Até quatro operações simultâneas, orçamento de leitura e escrita StandardRead/StandardWrite, reserva conservadora para finalização, retry inicial limitado a quatro tentativas/30s de janela de agendamento. Operações nativas em voo não são canceláveis pelo scheduler. PlayerRemoving congela mutações; BindToClose prioriza finalização dentro de 25s. Deadline não garante commit em indisponibilidade extrema, crash ou shutdown abrupto; o último checkpoint confirmado é preservado, e progresso recente não confirmado pode ser perdido. Se resposta de liberação for perdida, retry nunca pode assumir outro token; pode restar confirmação ambígua. Lease expira sozinho. Sem serviços externos, HTTP, API keys ou acesso a dados reais.
- InventoryService mantém BR_Inventory (snapshot v1), BR_InventoryAction equip e concede recompensas exclusivamente por eventos confiáveis já existentes. Novo action preference com exatamente chave/valor, allowlist e rate limit de 0,25s, sem alvo ou grant. BR_LocalQuality e BR_LocalReducedMotion são escritos pelo servidor para espelhar preferências; cliente solicita apenas intenção. BR_ProfileStatus mostra atraso de salvamento. Sem novos remotes, sem alteração de XP/créditos pelo cliente.
- Bootstrap bloqueia experimentos, entrada em impacto e arena até perfil ativo. O mapa, efeitos, combate, física, inventário P07, regras e limites anteriores são mantidos. 21 dos 25 scripts anteriores mantêm blobs idênticos. Não altera contratos visuais ou de duelo.

## Verificações offline executadas
- tests/persistence_mock.lua: 47 asserts em Lua 5.4 sobre código puro real (adaptação de anotação e table.freeze).
- tests/persistence_lifecycle_mock.lua: 13 asserts sobre PersistenceService real, com Roblox/task/clock/Players/DataStore mockados. Inclui autosave, falha de finalização, rejoin, saída durante load em voo, versão desconhecida, shutdown e zero acesso nativo em Studio.
- tests/inventory_service_mock.lua: 28 asserts, inclui regressão P05, perfil indisponível, preferência isolada, recusa de argumento extra e de grants. Total 88. Hash Git blob de todos os arquivos locais usados confrontado com repositório. Não são testes do motor Roblox.
- Instalador cumulativo: 29/29 fontes conferidas (21 intactas por blob e instalador previamente validado; oito adicionadas/alteradas por leitura), 23 módulos, 44 referências resolvidas, 3548 linhas. Gate live false. Nenhum ID numérico de asset.
- Native Luau compile/analyze, Rojo e todas as regressões restantes não foram executadas localmente. CI desativada, Studio e serviço real pendentes. Nenhuma publicação, merge ou despesa.

## Referências oficiais
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/reference/engine/enums/DataStoreRequestType
