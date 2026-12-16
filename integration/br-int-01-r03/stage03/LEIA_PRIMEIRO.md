# BREAK REALITY — Stage 03 | Missões e economia

**16/12/2026 — candidato de código reversível, NÃO homologado, sem publicação.**

Ordem: `docs/br-int-01-r02/STAGE03_MISSOES_E_ECONOMIA.md`. Base imutável:
`dev/br-int-01-r03@48bdcebed198c8a59971db355900f35a7e4bf586`.
Não há novo arquivo Roblox, importações, substituições, merge, gasto, gravações live,
compra de assets ou execução de Actions. A biblioteca de 18 modelos já importados
continua intocada. O arquivo local e a montagem BR008/HUD BR009 não foram abertos
nem homologados nesta etapa.

## Entrega

| Onda | Candidatas | RC nominal | Situação |
|---|---:|---:|---|
| A1 | 7 | 82 | Fonte conectada aos eventos legados de extração, receitas e ativação. Testes de regras e sessão offline; F5 pendente. |
| A2 | 5 | 47 | Regras e adaptador de coleção; teste em fixture. Sem ligação a âncoras reais; bloqueada. |
| A3 | 18 | 160 | Contratos server-only de regiões, interações, exposição, impactos e bancada; fixture. Sem ligação real; bloqueada. |
| Total A | 30 | 289 | 1.080 XP nominal; não é promessa de prêmios no lançamento. |
| B/C | 70 | — | 59 B e 11 C intactas, sem expansão. |

Catálogo aprovado SHA256 `68157003a556087969159ab4250615ebac12d02fd0414ec04642c24d2d518c72`
(100 linhas). O catálogo de execução A tem os mesmos IDs, XP e RC; cinco missões
legadas jamais pagam outra vez pelo journal. As outras duas de A1 exigem 3
ativações canônicas distintas e 3 receitas distintas. Sem exigir sequência rígida.
A2 usa quatro IDs distintos verificados, RNG servidor 70/25/5%, 1/3/8 RC,
cooldown individual 60–120 s, cap 20 sem reset ou farm recorrente. Raro/épico não
travam história. Exibição de 3 espécies de coleção exige propriedade real e não
consome espécimes. Prompt não desaparece globalmente após coleta individual.

A3 requer fatos confiáveis, ownership do jogador/estação/cubo, receita, limite de
ativações, prazo, sequência, alvos, velocidade, impacto e confirmação de percurso.
Parâmetros de tempo, velocidade, tentativas e rodada nos testes são **fixtures**,
não calibração da física. A inscrição das âncoras, ROJO/Studio e adaptadores
de eventos reais continuam pendentes. Nenhum placeholder declarado como arte.

**Compatibilidade histórica:** preservar todos os seis `a03_*` em progressão e
persistência legadas, inclusive a recompensa de PvP antiga. Bloquear novos grants
genéricos a03. Por conservadorismo, se historicamente pagos, `a03_explorer`,
`a03_gravity` e `a03_propulsion` suprimem novo prêmio dos equivalentes
`explore_sector`, `science_antigravity`, `science_propulsion`, sem dispensar
a prova do objetivo novo. `a03_extract` não altera first_discovery já pago;
`a03_duel` não habilita farm; `a03_secret` não substitui duas balizas distintas.
Revisar estas equivalências na homologação, nunca descontar prêmios históricos.

## Economia e segurança

A extensão R03 v3 separa fatos, claims, coleção, tokens trocados, cosméticos,
equipes, revisão e totais derivados; não altera schema P08/BR_Profiles_v1.
Ledger e migração separados do legado. `ResearchPersistenceR03` usa envelope
próprio versionado e store injetado em fixture, sem DataStoreService e sem
bootstrap; preserva perfis válidos, rejeita inconsistências, impede operações
duplicadas e concorrência via lease, geração, sequência e revisão. Se o resultado
de uma gravação for incerto, repetir a mesma operação/recarregar, nunca cobrar
de novo. Política de retenção/quota persistente futura não homologada; cap 20
permanece. Não migrar dados live.

Preços candidatos (RC): neon_pulse 45, amethyst_core 80,
holographic_display 90, cherry_blossom 120, golden_resonance 150, void_emperor 250.
Compra/equipamento/troca testados em fixture apenas, servidor decide preço,
allowlist, saldo, posse; saldo não negativo; troca guarda 1 espécime de cada
raridade. Sem item real liberado, sem Robux e sem bônus PvP. Journal inglês
exibe LOCKED/AVAILABLE/COMPLETED, progresso, objetivo, saldo, histórico, posse
(contagem) e aviso de sessão. Nenhum remote novo de compra/grant. Loja e
persistência live continuam bloqueadas. Não foi alterado o HUD BR009.

## Validação executada

Da raiz do repo:
```sh
python3 integration/br-int-01-r03/stage03/tests/static.py
luatex --luaonly integration/br-int-01-r03/stage03/tests/offline.lua
```

- 28/28 grupos de testes offline (compatibilidade LuaTeX 5.3, sem motor Roblox).
- 3/3 grupos estáticos: 50 dos 55 blobs originais de `src/` idênticos;
  5 alterados, 5 adicionados; catálogo idêntico; gates de ativação.
- 10/10 fontes alteradas/adicionadas passaram no parser Lua 5.3; **não é
  compilação oficial Luau**. Compilador oficial indisponível neste ambiente.
- 14/18 mocks anteriores passaram. Os quatro abaixo falham **igualmente**
  nos 55 blobs exatos da base e neste candidato: não são regressões introduzidas
  pelo Stage 03. Não foram mascarados nem removidos:
  - alpha02_layout_mock: assertion `recovery`;
  - world_mock: assertion `ART002 bounds/budget`;
  - core_arena_mock: dependência InventoryService ausente no mock;
  - inventory_service_mock: require antigo (assertion linha 44).
  A futura homologação deve revisar os quatro, incluindo as asserções de arte,
  antes de declarar estabilidade integral.

| QA | Evidência / estado |
|---|---|
| M01 | Offline PASS: CSV id/recompensa, repetição, compatibilidade a03. |
| M02 | Parcial: regras testes de fraude, token, alvo, sequência, spam e ownership; raycast, distância real, replicação e alterações locais exigem motor. |
| M03 | Offline PASS: progresso, cancelamento, expiração, recomeço e isolamento; física real pendente. |
| M04 | Pendente: quatro pontos reais, rotas, interior, colisões / pontes. |
| M05 | Pendente: tela PC/celular, textos e convivência com HUD/menu. |
| E01 | Offline PASS: preço servidor, saldo, XP, duplicações, ownership. |
| E02 | Offline PASS em fixture isolada: migração, falhas antes/depois, retry, lease, restart, reentrada. |
| E03 | Parcial: loja bloqueada, sem remote e sem bônus na fonte; PvP real pendente. |
| B01 | Pendente: Luau oficial, Roblox F5, logs de missão real. |
| B02 | Pendente: evidência visual, FPS PC fraco/celular; multiplayer apenas em ambiente autorizado. |

## Próxima etapa — somente quando a fundadora estiver em casa

1. Abrir a cópia recuperada R03 que já possui os 18 modelos; **não repetir
   importador**, não publicar. Conferir se o preparador de montagem Stage 02 já
   foi executado; se não, seguir apenas a instrução indicada pelo desenvolvimento.
2. F5 no candidato local recuperado e registrar saída/evidência de montagem
   BR008 (121 placements / 1052 MeshParts conforme manifesto), materiais,
   visuais e HUD BR009. Não substituir arte aprovada.
3. Depois desse gate, o desenvolvimento prepara um candidato local Stage 03
   compatível, testa A1, inspeciona os quatro pontos A2 e as âncoras A3 e calibra
   bancada. Só após evidência real habilitar cada missão. Sem liberar loja,
   DataStore live ou PvP publicado nesta etapa.

Não há ação manual obrigatória durante o plantão; não é necessário importar os
18 modelos novamente.
