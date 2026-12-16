# BREAK REALITY — Stage 04B.2 / 16-12-2026
**Entrega técnica reversível; QA do Roblox Studio NÃO EXECUTADO; não é homologação.**

## Escopo efetivamente implementado
- Fonte: commit-base `d51f82721b7b3bc152b7e472069e51f10bca3de5`; branch `dev/br-int-01-r03-stage04a`.
- `Stage04B2Plan.luau` registra 104 novos posicionamentos (sem editar o manifesto BR008 original): 6 módulos da avenida principal de **80 studs**, 14 módulos de vias secundárias de **44 studs**, 72 pavimentos aprovados e 12 elementos de mobiliário urbano aprovados. Dos 14 módulos secundários, **dois são candidatos de tabuleiro de ponte** em x=±184, z=-616.
- Quatro áreas de passeio nos quadrantes oeste/leste e norte/sul; ruas e calçadas usam meshes/colliders clonados de templates aprovados. O canal em x=[168,200] e [-200,-168] está **reservado no plano**; nenhum volume de água ou escavação foi criado. Tabuleiro de rua NÃO equivale a ponte aprovada sobre água.
- Avenida sul contínua geometricamente desde a antiga borda z=-464 até z=-752; nenhuma alteração de escala ou substituição de arte. Envelope ±768 não significa mapa inteiramente jogável.
- `Stage04B2Candidate.luau` revalida os 18 modelos da biblioteca através do loader existente, clona as peças verdadeiras, aplica pivôs e colliders, mantém visual `Atomic`, e devolve raiz QA fail-closed. Não há IDs fictícios, fallback de blocos visuais, downloads ou novos assets.
- `WorldBuilder.luau` monta a extensão **somente** quando `RunService:IsStudio()` e `workspace:GetAttribute("BR_Stage04B2QA")==true`; esta condição deve estar configurada na cópia QA ANTES de iniciar Play. A recuperação inclui somente footprints de piso realmente montado e retorna ao checkpoint original se não encontrar piso seguro.
- Sem alterações em ArtData aprovado, Alpha02, HUD BR009, P03/P04, catálogo, economia, DataStore, quests ou PvP.

## Instalação local
1. Baixe o ZIP desta branch (ou checkout completo da branch), com seus caminhos mantidos. Requer a cópia **Stage031** ou **Stage04B1** em formato `.rbxlx` com o mesmo registro de IDs local original. Se sua cópia ainda é Stage02/Stage03, primeiro use o atualizador Stage031 do pacote oficial já arquivado no Drive.
2. Execute `integration/br-int-01-r03/stage04b2/ATUALIZAR_BR04B2.cmd`; selecione a cópia local, ou use `python integration/br-int-01-r03/stage04b2/tools/update_local_stage04b2.py "entrada.rbxlx"`.
3. O instalador confere o conjunto de 63 fontes e seus hashes e atualiza WorldConfig/ArtLoader ao baseline 04B1, preserva bytes não-código, biblioteca 18/390 e 557 malhas Alpha02 quando montadas, não reimporta arte, não substitui original e gera `*_STAGE04B2_QA.rbxlx`. Em divergência, bloqueia sem saída parcial.
4. Abra **somente a cópia** no Studio. Se a arte ainda não foi preparada, respeite integralmente o fluxo Stage031 do preparador original; nunca repita importação ou preparador já aplicado. Em modo edição, com a montagem validada, marque opt-in: `workspace:SetAttribute("BR_Stage04B2QA",true)`. Use Play/F5 local. Ao terminar, remova o atributo ou deixe-o false; em runtime não Studio a extensão nunca é ligada.
5. Validar visual, interseções, passarela, alinhamento do terreno/níveis d'água, pontes reais, caminhada, colisão, dispositivo modesto/mobile, FPS, RAM, streaming e portal/missões. **Não publicar**. Nenhum desses testes foi executado aqui.

## Testes reproduzíveis
`python3 tests/stage04b_geometry.py`
`python3 tests/stage04b2_geometry.py`
O segundo teste é somente de dados e bounds projetados; não mede qualidade visual nem física. O script de atualização foi estruturado para negar fonte adulterada e arte parcial; prova com XML real e Studio ainda pendente.

## Limitações explícitas
Este marco é uma expansão física **candidata montável em QA**, não os bairros prontos para entrega comercial. Não existem edifícios novos homologados nessa extensão, nem canais de água efetivamente escavados, nem o cenário inteiro 1536x1536 preenchido. As duas peças de ponte usam o modelo de rua aprovado como **deck provisório para verificação geométrica**, sem se declarar ponte final. A continuação exige perfis d'água/terreno e asset artístico aprovado para pontes, além de homologação das rotas. Não fazer merge ou publicação sem direção.
