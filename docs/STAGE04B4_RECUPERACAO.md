# BREAK REALITY — Stage 04B.4 | Recuperação QA4
17/12/2026 — candidata técnica não homologada.
Ordem oficial: https://docs.google.com/document/d/1q7F8XW1eGsasILpnNNxd-rbtyauxkYX2/edit

## Continuidade e reprodução
- HEAD inicial: 5cbd7b605cf653215b281a1a0d125c451f2981fa.
- Correções QA4 integradas: 97593d87bf983acb44119959bb1f90c45c2c5af0 (WorldBuilder, Stage04B3Plan, Stage04B3Candidate, HUD e Interaction).
- QA4 original SHA-256: f1798d1444a32ac1755d2365fa4a22734c8fb5ed3f34db26fe2abcef47738c28.
- BREAK_REALITY_STAGE04B4_RECUPERACAO.rbxlx: 12.565.115 bytes, SHA-256 9d810239fcc6bb4aaf8a9e218ac2f51496bed3cf2a9bdc3c597b430e87ccedef.
- Mantidos 557 MeshParts Alpha02 e 390 MeshParts/18 modelos importados, registry local e demais propriedades. 69 fontes Luau: altera WorldBuilder e adiciona dois módulos B4. B4 habilitada exclusivamente no Studio por atributo de Workspace; B3 histórico preservado.
- Montador offline integration/br-int-01-r03/stage04b4/tools/build_consolidated.py aceita a QA4 exata, não sobrescreve a entrada e verifica preservação. Python padrão, Linux Mint/Vinegar e Windows; não é necessário executá-lo para abrir o arquivo pronto.
- Sem Gemini/GEM-001, publicação, merge, compras, upload ao Roblox ou exclusão/substituição de aprovados.

## Implementação
- Preservadas 104 colocações B2: avenida 80 studs, travessas 44, passeios e dois tabuleiros aprovados.
- 31 colocações adicionais: quatro interiores comerciais ARC002, dois MON001, MON002, SCI009, ENR005, oito módulos de rua, oito árvores, quatro luminárias, banco e flores. Seis edificações comerciais contando dois interiores originais BR008.
- Dois canais de 32 studs, água Terrain Water real por 19 regiões disjuntas de voxels alinhadas à grade de quatro studs, margens, guarda-corpos e pilares. Voxels iniciais devem estar vazios; rollback de cada região em erro.
- Dez bancos conectados e costa em cinco patamares laterais afunilados. Seis tiles Alpha02 conflitantes mascarados reversivelmente, outros dez mantidos. Base central visual não vira piso de gameplay.
- APEX recebe monumento aprovado e jardim energético, não cidadela completa. Quatro lotes residenciais são reserva de solo, não casas. Nenhuma torre genérica reconstruída.
- 840 BaseParts adicionais calculados: 508 malhas reutilizadas, 262 colisores, 70 elementos estruturais; teto 850. 15 luzes sem sombras, máximo 16. Clones decorativos sem colisão, toque ou raycast. Colisões conforme manifesto. Streaming Atomic, raios preexistentes 128/384 studs. Luz/exposição revisadas, HUD e interações QA4 mantidas.
- Falha na expansão restaura visual Alpha02 e iluminação, tenta restaurar Terrain, informa BLOCKED_BASE_WORLD_RUNNING e mantém gameplay de base. Não altera missões, inventário, persistência, PvP, cristais, progressão, física, catálogo R4 ou ArtData oficial.

## Evidências executadas offline
- 18 suítes Lua via texlua (Lua 5.3): 18/18 aprovadas, sem física/renderização/multiplayer Roblox.
- Python stage04b_geometry.py, stage04b2_geometry.py e stage04b4_geometry.py: 3/3 aprovados. Contrato novo verifica limites, disjunção de água/solo, área coberta, não sobreposição AABB de colocações com ruas/props existentes, hashes e orçamento.
- stage04b4_water_mock.lua passou: preenchimento simulado, rollback total, ocupação inicial protegida, falha parcial injetada, seis máscaras.
- Assemblagem XML passou: 69 fontes, 947 MeshParts de origem preservados, seleção de recuperação, IDs únicos.
- Regressão histórica stage04b3_contract.py falhou pelo pin antigo WorldBuilder; stage04b3_geometry.lua falhou por exigir P.blocks da primeira QA, estrutura que a QA4 já não usa. Não adulteradas para sinalizar verde.
- validate_alpha02.py bloqueada por ausência de trimesh e insumos GLB locais; XML não substitui medição de triângulos. Compilador Luau nativo não instalado. Workflows no GitHub têm extensão .disabled, não reativados sem certeza de franquia gratuita. Nenhum job CI alegado.
- Teste Lua é execução de mocks, sintaxe compatível, não compilação Luau nativa.

## Pendências
Aprovações dos lotes 001–009 e catálogo R4 preservados. A QA4 contém somente 18 modelos com recibo de importação. Coleção completa, arquitetura residencial e cidadela APEX monumental não materializadas; sem IDs/recibos adicionais não há como representar todas as malhas reais sem importação Roblox. Proporção conceitual 80% VOLT/20% APEX mantida como direção, não certificada por área visual. Costa escalonada, não malha orgânica final. Água nativa não implica natação homologada: recuperação existente preservada. HUD/exposição exigem inspeção visual.
Nenhum teste Studio, render, FPS/RAM em aparelho físico, carregamento remoto total de IDs ou multiplayer realizado nesta sessão. Abertura/F5 não executados; arquivo estruturalmente preparado para abrir sem importações individuais. Não é candidato de publicação.
