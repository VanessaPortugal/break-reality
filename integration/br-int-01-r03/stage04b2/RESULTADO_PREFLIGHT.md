# Stage 04B.2 — Preflight de integração (16/12/2026)

Branch: `dev/br-int-01-r03-stage04a`. Base antes desta etapa: `d51f82721b7b3bc152b7e472069e51f10bca3de5`.

## Testes efetivamente executados
Auditoria estrutural independente em JavaScript sobre os arquivos de código e dados **lidos da branch após os commits**: **21/21 verificações PASS**, sem erro. Conferiu: vínculos das fontes GitHub, pins de cinco fontes no instalador, raiz/atomicidade/no-overwrite e registro ArtData, gating Studio, montagem QA, recuperação restrita a footprints, nomes únicos, 104 colocações, 6 avenidas, 14 vias secundárias (2 decks QA), 72 calçadas/passeios, 12 itens urbanos, 2 corredores de canal apenas reservados, referências dos templates BR008, contagem esperada 788 MeshParts/280 colisores e limites geométricos ±768 sem invasão do BR008 anterior.

Verificações de geometria estão baseadas no manifesto; **não são execução do Python `tests/stage04b2_geometry.py`**, que foi versionado mas não executado nesta sessão. Também NÃO foram realizados compilação Luau oficial, workflow Actions, Roblox Studio/F5, validação real de colisão, terrain/water, teste de 2 jogadores, RAM/FPS/mobile ou atualização de um XML local real. Nenhum resultado desses testes foi presumido.

## Alterações / preservação
- Alterados: `WorldBuilder.luau` (montagem somente Studio sob opt-in), nova dupla `Stage04B2Plan.luau` e `Stage04B2Candidate.luau` (templates reais e colisores), teste de geometria, atualizador XML offline com blobs fixados e documentação.
- Inalterados: `ArtDataR03.luau`, acervo BR008, Alpha02 original, HUD BR009, catálogo, inventário, progressão/P03/P04, PvP, DataStore e assets R4.
- Nenhuma publicação, merge, exclusão, upload de assets, CI acionada ou gasto.

## Estado da homologação
**QA_CANDIDATE / NOT_ENGINE_VALIDATED.** Continuam pendentes passeios conectados e testados por avatar, escavação e água dos canais, pontes artísticas definitivas, edifícios de bairros, otimização medida em mobile/PC fraco e validação Studio do instalador. O layout 1536×1536 é apenas envelope, não um mundo totalmente concluído.
