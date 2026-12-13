# PLAY VOLTAGE! — BREAK REALITY / P10 ALPHA 02

**Candidata para montagem local. Não publicada, não homologada no Studio.** A geometria real está nos seis GLBs; o RBXLX preparatório contém os sistemas cumulativos, mas não contém os MeshParts importados. Não existe fallback para o mapa antigo. Não execute o instalador isolado do R5 ou o cumulativo sobre uma instalação existente.

## Montar no Studio

1. Abra `BREAK_REALITY_P10_ALPHA02_PREPARAR.rbxlx` (File > Open). Permaneça em Edit mode, sem Play. Não é necessário executar o instalador.
2. Em File > Import, selecione os seis arquivos de `IMPORTAR/01_CENAS` (PLAZA, LAB, TRAIN, ARENA, ROAD, TERRAIN). Use importação como Model, Scale Unit = Studs, Y para cima, Merge Meshes desativado, Add to Workspace e Anchored. Não importar como pacote. Desative Upload to Roblox para teste local quando a opção estiver disponível. Se o Studio exigir upload de assets, autorização/moderação ou despesa, pare: nenhuma publicação ou cobrança está autorizada. Não confunda importar com publicar a experiência.
3. Confira os seis Models diretamente em Workspace, com nomes iguais aos GLBs sem a extensão (`BR_A02_PLAZA`, `BR_A02_LAB`, `BR_A02_TRAIN`, `BR_A02_ARENA`, `BR_A02_ROAD`, `BR_A02_TERRAIN`). Não é necessário posicioná-los manualmente. Na Command Bar (View), cole e execute todo `tools/MONTAR_ALPHA02.luau`. Aguarde a mensagem `BR_ALPHA02_MONTAGEM_OK`. Se houver erro, não tente contornar a verificação ou executar o mapa antigo. Guarde a mensagem e o stack. O script valida as seis cenas antes de substituir as cópias importadas; os GLBs no disco não são alterados.
4. Logo e seis ícones R4: importe os sete PNGs de `IMPORTAR/02_IMAGENS` pelo Asset Manager, somente se autorizado e gratuito; obtenha seus IDs reais. Edite a tabela `ids` em `tools/REGISTRAR_R4_LOGO.luau` e execute na Command Bar. Não use os zeros. O script registra os sete de uma vez. Até então, o menu/inventário indicam pendência de imagens; nenhum ícone ou logotipo fictício substitui o original. Os quatro PNGs de `03_TEXTURAS` são reserva; os GLBs já trazem imagens incorporadas quando aplicável. Confira SurfaceAppearance e texturas importadas.
5. Execute `tools/TEST_P10_ALPHA02.luau` em Edit mode. Confira `BR_ALPHA02_GEOMETRY_OK` e `BR_ALPHA02_IMAGES_REGISTERED`. Salve a montagem em arquivo local, depois Play com R15. Não publique. O instalador `INSTALL_P10_ALPHA02.luau` só é alternativa para Baseplate nova.

## Escopo e mudanças
- Seis GLBs derivados das cenas originais R5, 557 malhas / 790.412 triângulos, sem decimação. Agrupamento por material e célula espacial, UV/normais e materiais mantidos. A praça preserva 556.104 triângulos. Laboratório: máquinas ajustadas para as rotas, oito consoles originais repetidos/alinhados e reator elevado. Terreno ajustado ao nível da circulação. Não são novas imagens ou blocos ilustrativos.
- Praça, laboratório, treinamento, arena, superfícies viárias e terreno. A expansão completa de cidade/1536 studs não está liberada. As áreas caminháveis são deliberadamente restritas; o cenário de terreno não é integralmente transitável.
- Cinco pisos, dois caminhos e 49 colisores auxiliares invisíveis; aproximações conservadoras de obstáculos, não colisão integral de cada malha. Arena competitiva continua 40×40. Validar rotas, limites e recuperação reais no Studio; o mapa antigo de plataformas não é gerado no runtime.
- HUD reposicionada, perfil afastado dos controles inferiores, hotbar e menu responsivos; logo e ícones usam os registros autorizados. Iluminação e efeitos R5 mantidos/adaptados. Nenhuma nova compra de áudio.
- P09 CORE: autoridade, progressão, acesso temporário, PvP e regras preservadas no código. Alterações de coordenadas e apresentação exigem nova regressão. A CI P09 CORE não certifica Alpha02.

## Output e playtest
- `[BR ALPHA02 IMPORT]` ou `BR_ALPHA02_MONTAGEM_OK`: etapa de montagem. Erro de nome, contagem ou escala deve ser tratado antes de Play.
- `[BR ALPHA02 ART]`: verificar imagens/malhas e permissões. `[BR]` e stack nos scripts BreakReality: investigar como problema do jogo. Uma mensagem com stack apontando exclusivamente para um plugin externo deve ser reproduzida sem o plugin; não apagar nem esconder avisos do jogo. Não recebemos o Output do playtest anterior, portanto não classificamos avisos específicos.
- Testar PC e celular: menu em resolução menor, perfil sem cobrir controles, B e I/O, hotbar, 8 bancadas, extração/aplicação/ativação/combinação, exploração, quedas e recuperação, fila PvP, teleporte, round, resultado, desistência e desconexão. Verificar FPS e memória especialmente na praça; 790 mil triângulos não garantem desempenho móvel. Registrar capturas reais e Output. Testes de colisores e orientação no motor são obrigatórios.
- Publicação futura restrita somente mediante autorização expressa: experiência de teste separada com acesso Playtesters, IDs reais de universo/lugar e até oito contas autorizadas via CONFIGURE_ALPHA02. Sem DataStore de produção, monetização ou acesso público. Progressão temporária por servidor. Não execute publicação agora.

## Evidência
110 verificações offline de arquivos/geometria/rotas, 27 verificações de layout em Lua 5.4, igualdade das 44 fontes no XML e instalador. Nada disso é execução do Studio, compilação Luau nativa ou aprovação estética. As malhas e imagens ainda precisam ser importadas no Studio. Orçamento adicional R$ 0.

Referências: https://create.roblox.com/docs/studio/importer ; https://create.roblox.com/docs/art/modeling/specifications ; https://create.roblox.com/docs/production/publishing/publish-games-and-places .
