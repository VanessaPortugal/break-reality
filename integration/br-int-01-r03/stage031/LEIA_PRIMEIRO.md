# PLAY VOLTAGE! — BREAK REALITY | Stage 03.1
**Candidato reversível de código e atualizador offline — 16/12/2026. NÃO HOMOLOGADO.**

Base Git confirmada: Stage 03, commit `0b461190a73307647298231752536b6146599ebe`.
Branch de entrega: `dev/br-int-01-r03-stage031`. Sem merge, publicação, Actions,
gasto, nova importação ou substituição de assets. A coleção aprovada e o
HUD BR009 estão preservados. O próprio código de arte, catálogos, regras legadas
de persistência e ProgressionRules não mudaram.

## Correções reais e testes antigos
| Falha | Causa raiz | Correção |
|---|---|---|
| alpha02_layout_mock | Limites antigos de 301 studs; configuração R03 já é ±512 e queda abaixo de 8. | Testa limites exatos R03, queda, recuperação fora dos limites e distingue envelope de piso real. |
| world_mock | ART002 ainda esperava ±256 e praça 64×48; R03 usa ±512 e praça 320×192. | Atualizado para valores R03 existentes, sem mudar orçamento 800, arenas, corredores, rampas, estações, limites de cubos e outras asserções. |
| core_arena_mock | ArenaService exigia InventoryService em um require morto (grants a03 removidos). | Removida dependência sem uso; PvP, regras e protocolo preservados. |
| inventory_service_mock | Mock P05 só sabia carregar ProgressionRules e WorldConfig; não representava UserId nem extensão R03. | Mock carrega módulos reais, identidades distintas e testa journal, loja bloqueada e não concessão do a03_duel. |
 
Os 18 mocks antigos passaram; os 28 grupos Stage 03 passaram sem alterar seus
testes. O teste estático original do Stage 03 foi reexecutado no checkout-base;
o Stage 03.1 tem static.py independente com novos hashes. LuaTeX é compatibilidade
Lua 5.3, não compilação oficial Luau. Oficial indisponível no ambiente.

## Missões
- A1: 7 conectadas previamente aos eventos reais do servidor (extração, ativação,
  terminal, receitas). Regressão em ProgressionRules, InventoryService e sessão.
- A3: duas conexões adicionais implementadas, **condicionadas à validação real
  em runtime**. Welcome to Volt City: piso existente da praça e entrada sul
  do laboratório, raycast, Guard, humanoide vivo e 1,5 s de permanência contínua;
  não conta fuga, troca de personagem, lacuna de amostragem ou exploração PvP.
  Impact Training: callback exclusivo do P03 após sucesso real de Knockback,
  pads existentes inspecionados, 3 impactos ambientais distintos, sem farm PvP.
  A bridge é iniciada somente após mundo, 121 placements/581 colliders/1052
  meshes montados e estruturas verificadas; se faltar o piso/pads, não abre a
  missão. São 9 candidatas conectadas condicionalmente, NÃO 9 testadas no Studio.
- 21 demais A: 5 A2 e 16 A3 continuam fechadas. Sem placeholders, sensores
  inventados, economia liberada ou arte alterada. O novo BenchBridgeR031
  transforma observações verificadas por um futuro probe real em eventos
  server-only com ID, estação/cubo, token de ativação, receita, prazo e refresh.
  Testado em fixture; não há sensores calibrados e não é chamado no bootstrap.
  PortalR03 tem pré-validação de lista completa, âncoras BR008 reais, distância,
  linha de visão, cooldown, rollback e limpeza em erro; continua sem bind.
  Signal/POIs/interiores/monumento, coleção, vitrine de espécies e os desafios
  físicos dependem de QA real e registro confiável de âncoras. 59 B, 11 C intactas.
- Não há recompensa fraudulenta do cliente, nova remote de grants/compra nem
  concessão a03 histórica. O teste de bridge usa o domínio e ResearchSession
  reais com fatos de fixture; não simula a física do motor.

## Economia, UI e desempenho
Carteira e histórico por origem, coleção Common/Rare/Epic/cap 20 e prévia dos seis
cosméticos com preços derivados do servidor, posse individual e equipados,
adicionados ao journal em aba somente leitura. A loja aparece explicitamente
LOCKED, sem botões de compra, equips reais, efeitos cosméticos não homologados
ou vantagem competitiva. Preservada a transação/migração em fixture do Stage 03;
nenhum DataStore live. Interação, guia e prompts de cristais respeitam journal
aberto, inventário, menus, duelo e ragdoll. HUD BR009 intocado.
 
Recuperação continua checando limites a cada 0,2 s; raycast/headroom de checkpoint
parado limitado a 1 s ou deslocamento ≥2 studs; falhas de recuperação não geram
log a cada frame (limite 5 s). Isso é uma redução teórica de trabalho, não FPS
medido. Streaming visual atômico nos 121 chunks, floors estruturais persistentes,
controles existentes, 8 bancadas e guardas P03/P04 preservados. O carregamento
real, consumo de RAM e GPU, streaming e qualidade no PC fraco/mobile ainda não
medidos. Manter parâmetros de streaming e qualidade já escolhidos, não ocultar
arte para fabricar desempenho. PvP permanece o mesmo protocolo; multiplayer
real pendente.

## Mapa — auditoria geométrica
`tests/world_audit.py` lê os 581 colliders da manifestação exata, sem inventar
malha. Verifica 18 modelos/390 mesh nodes de template, 121 placements/1052 mesh
nodes clonados e 581 colliders. Alpha02 contém 557 mesh nodes; no mundo montado
são pelo menos 1.609 MeshParts visuais, além de estruturas, templates server-side
e instâncias de gameplay; não confundir contagem com memória/FPS.
Grade de 1 stud, expansão de obstáculos 1 stud, altura livre 5,1 studs,
apenas solo. Rotas aproximadas positivas: spawn, laboratório, treinamento,
junção z=-272, avenida sul, ponto aproximado do interior oeste, ligação leste.
Centro do interior leste (35,-326) e aproximação do monumento (10,-331) estão
bloqueados na aproximação (2 studs do ponto alcançável). Não são pontos aprovados
nem prova de interior jogável. Verificar entrada, escadas, malhas, PBR, pontes,
meios-fios, vias e portais no Studio. A posição de montagem (0,12,-352) é
hipótese original, mantida sem escala ou alteração. Alvo elevado atual (x=0)
não tem cobertura comprovada pelas faixas das 8 bancadas; não conectar
ciência/experimentos por proximidade fictícia.

## Atualização local — não execute durante o plantão
A cópia real `BREAK_REALITY_R03_RECUPERACAO_LOCAL.rbxlx` da conversa foi
inspecionada offline: 55 fontes Stage02, registro local verificado dos 18
templates, preparador original, código desativado, **Workspace vazio e sem pasta
BR008_Imported**. O arquivo é pré-montagem, não jogo homologado. O registro da
árvore Git é deliberadamente NOT_RUN; substituir ArtDataR03 pelo Git bloquearia
a montagem. O atualizador preserva byte a byte o ArtData verificado e o
preparador. Hash do XML recuperado:
`8a799c2d87bd6d0901c41d01732691f61562c1d0e45b258c1c2f81bb30709fa8`.

1. Extraia o ZIP em pasta nova. Duplo clique em
   `integration/br-int-01-r03/stage031/ATUALIZAR_BR031.cmd`. Selecione seu
   XML local recuperado mais recente. Se for formato binário .rbxl, primeiro
   salve uma cópia .rbxlx no Studio. O Python já utilizado anteriormente basta;
   sem downloads de dependências. Também funciona por linha de comando:
   `python integration/br-int-01-r03/stage031/tools/update_local.py "copia.rbxlx"`.
2. Aparece uma nova cópia com sufixo `_STAGE031_CANDIDATO.rbxlx`, original
   intocado, código 63 fontes, hash e indicação `PREPARATION_ONLY` ou
   `XML_ART_CHECKED`. **Não é um pacote de jogo já montado.** Nenhuma sobrescrita,
   upload, API key, ação de rede ou script executado pelo atualizador. Se os
   hashes, registro, preparador, arte parcial ou nomes divergirem, ele para.
   Não apague nem renomeie modelos/registro para contornar a falha.
3. Abra a nova cópia LOCAL no Studio (não publicação). Se `XML_ART_CHECKED`,
   **não** execute preparador de novo. Se `PREPARATION_ONLY` e o preparador
   nunca foi executado naquela cópia, use uma única linha na barra de comando,
   em modo editar, sem F5:
   ```lua
   require(game.ServerStorage.BR_PREPARAR_R03)()
   ```
   O preparador original carrega os assets existentes (sem reenvio/importação de
   novos assets), verifica IDs e libera scripts só depois da validação.
   Se houver erro, interrompa sem repetir nem contornar. Saída esperada:
   `BR_R03_RECOVERED_OK`. Se já montou em outro arquivo local, selecione aquele
   no passo 1 em vez de preparar a cópia vazia de novo.
4. Consulte Explorer e saída; confirme os 18 templates, 557 Alpha02, PBR e HUD.
   Salve somente local. F5, teste chegada, extração, combinação, terminal e
   treinamento. Registrar logs/prints. Se alguma falhar, mantenha o original.
   Não publicar, ativar loja, APIs live ou multiplayer antes de autorização.

O atualizador foi ensaiado **com o XML recuperado real**, gerando e descartando
uma cópia local temporária e confirmando original intacto/registro intacto/
scripts desativados; não disponibilizamos um .rbxlx supostamente jogável sem
montagem. Também dois fixtures sintéticos de XML montado (Stage02/03) testam
preservação de todos os nós não-código, hash do código, integridade da biblioteca,
negação a fonte/artes adulteradas, não sobrescrita e falta de saída parcial.
Somente os códigos e hashes do atualizador entram no Git/Drive; o arquivo pessoal
original e seu registro validado não são substituídos nem publicados.

## QA restante
- Luau oficial: indisponível. Parser compatível LuaTeX e mocks não substituem
  compilação Luau e motor.
- Motor: F5, real A1/novas conexões de A3, R15, colisão/rotas/portal, âncoras e
  física dos experimentos; nenhuma ativação de cristal sem quatro pontos reais.
- UX: journal/aba wallet, HUD original, controles mobile/teclado/gamepad, menu,
  guia e PvP, safe area e texto.
- Desempenho: times de carga, memória/RAM, FPS, streaming e PBR no PC modesto e
  celular; teste de 2 jogadores aprovado só em ambiente autorizado.
- Não liberar compras, cosméticos visuais reais, DataStore ou publicação.
