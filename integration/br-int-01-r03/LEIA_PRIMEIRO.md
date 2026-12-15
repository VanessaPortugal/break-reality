# PLAY VOLTAGE! — BR-INT-01 R03 / entrega técnica 01
**Status: código de integração produzido; BLOCKED_ART_IMPORT; não é uma build jogável homologada.**

## Origem e execução
- GitHub privado: `VanessaPortugal/break-reality`, branch `dev/br-int-01-r03`; base PR13 `cb1f535905550d803bd1935c0b00e969ee181083`. Documento oficial R03: `docs/br-int-01-r02` commit `29c89c9698785630b8792c9ec9cabb2383e813db`.
- Drive corporativo: pasta BR-INT-01, `1jhuHXMxQvtdMzwcyQFEhpp9M95xn9tZa`.
- Base recuperada: atualizador Alpha03 original (SHA256 `3efc558947c44a96b5052297c6347926ddd3728874b872e41b87a40fd1f66181`). O RBXLX local efetivamente gerado não foi encontrado no Drive/GitHub/Library. Não substituir por demo P09.
- Acervo BR010 reconstruído a partir das partes oficiais: SHA256 `44db52876def400771f6ab16ab55dc5be924bf808db40b0df0c88deee506cd76`. 137 hashes internos e 59 GLBs conferidos. Os 18 GLBs BR008 obrigatórios e os 7 PNGs originais acompanham esta etapa; o restante permanece no acervo corporativo original. Não são placeholders. Não importar BR008_DISTRICT.glb junto dos módulos.

## Código entregue
`src/server/ArtLoaderR03.luau`: carrega somente templates reais em ServerStorage, valida IDs conforme registro, proprietário, moderação, permissão, nomes, contagem, escala; clona 121 posicionamentos, 581 colisores/5 rampas e 1052 MeshParts esperadas por manifesto. Não muda fonte original, não usa InsertService, não publica. A montagem só entra no mundo após validação e construção completa. `ArtDataR03` inclui dados de arte aprovados e registro propositalmente bloqueado; nenhuma chave nova de asset é inventada.

`tools/prepare_r03.py`: automação Python 3/Linux offline; verifica a biblioteca, valida a base Alpha02 por 44 hashes Git e a Alpha03 por reconstrução exata de 47 fontes; verifica a arte original/IDs e os 18 templates importados; só gera uma nova cópia se todos os gates passarem. Não sobregrava os RBXLX existentes. A hipótese rígida de deslocamento é (0,12,-352), yaw 0, escala 1. É uma candidatura técnica (não homologada): encontro na borda z=-272 do piso original de spawn; não altera Lab/Train/Arena/8 bancadas. A expansão genérica da Alpha03 fica inativa na candidata, e a recuperação usa união dos pisos originais e footprint do BR008 (queda ainda protegida). Ainda falta verificar altura e sobreposição do terreno R5 e percurso real, orientação dos modelos, colisores e acessos. O mapa 1536x1536 integral não está concluído.

`QuestCatalogR03`: 100 IDs oficiais, 30 A / 59 B / 11 C. Novo diário em inglês exibe apenas os cinco desafios que já possuem regras no servidor. Recompensas legadas mantidas (60 RC ao todo). Ganchos das missões experimentais A03 que duplicavam descoberta, premiavam rodada PvP ou dependiam da expansão genérica são desativados na candidata; os IDs históricos permanecem aceitos pelo ledger antigo, sem apagar saldos. As outras 95 missões continuam bloqueadas por dependências, não são anunciadas ao jogador. Sem compras, drops, novas recompensas, DataStore real ou moeda nova nesta etapa. HUD BR009 dinâmico, localização integral en-US, portais, cristal/economia e perfis de luz BR007 ainda precisam de integração e QA. O diário novo não tem remote de concessão.

## Verificação (não exige abrir Studio)
```
python3 tools/prepare_r03.py verify-library /caminho/BR010.zip
python3 tests/test_r03.py
```
A cópia executável só pode ser construída quando os registros dos 18 modelos forem legítimos, aprovados, com MeshIds e evidência de carga, e os modelos reais estiverem presentes na cópia Alpha03 em `ServerStorage/BR008_Imported`. A matriz oficial ainda não tem esses IDs. O registro `art/asset_registry.json` está BLOQUEADO e não deve ser preenchido com IDs de outros modelos. Não há autorização para novos uploads. Não pedir teste artístico nem importação manual ao QA nesta condição. O comando de construção documentado para quando houver pré-requisitos comprovados:
```
python3 tools/prepare_r03.py build /caminho/ALPHA02_FINAL.rbxlx /caminho/ALPHA03_QA_COM_TEMPLATES.rbxlx /caminho/registro_verificado.json /caminho/BREAK_REALITY_BR_INT_01_R03_QA.rbxlx --candidate-layout
```
A automação retorna `BLOCKED` sem criar build se faltar qualquer condição. O arquivo candidato, quando existir, ainda exige compilação oficial Luau, execução Studio e validação de direção. Nenhum mock ou teste estático é teste do motor.

## Restrições
R$ 0; zero chamadas de upload Roblox; sem Work; sem merge/publicação. Sem acionamento de CI paga. Arquivos originais preservados. Não conceder produção ou teste multiplayer por inferência.
