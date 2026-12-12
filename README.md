# BREAK REALITY — P02 (experimental)
 
Protótipo de extração, transferência e combinação de propriedades. P01 ainda aguarda validação no Studio; P02 não substitui esse gate. Sem serviços pagos, publicação ou persistência.

## Estrutura
- `src/shared/Properties.luau`: catálogo das três propriedades originais.
- `src/shared/Combinations.luau`: receitas de efeitos individuais e pares; validação de dois slots.
- `src/server/Prototype.server.luau`: laboratório, estações, propriedade de cada jogador, alcance, cooldown e estado.
- `src/server/PhysicsEffects.luau`: ativação, ownership, força temporária e limpeza.
- `src/client/HUD.client.luau`: interface com slots, combinação e cooldown.
- `default.project.json`: mapeamento Rojo original, inclui os novos módulos.
- `tools/INSTALL_P02.luau`: instalador offline dos cinco scripts; use nesta branch.
- `tools/TEST_P02.luau`: 37 verificações da lógica pura, sem física.
- `docs/TESTES.md`: regressões P01; `docs/TESTES_P02.md`: novos testes.

## Executar sem Rojo
1. Para validar P01 separadamente, use uma Baseplate nova e o instalador da branch dev/p01-audit.
2. Para testar P02, abra OUTRA Baseplate nova no Roblox Studio, em modo de edição. Não publique.
3. Nesta branch, abra tools/INSTALL_P02.luau e copie o conteúdo integral.
4. Abra View > Command Bar, cole e pressione Enter. Confira a mensagem no Output; salve localmente.
5. Ainda em edição, opcionalmente execute tools/TEST_P02.luau na Command Bar. Esperado: 37 verificações da lógica pura aprovadas.
6. Clique Play e execute os roteiros P01 e P02. O laboratório existe durante Play.
7. Use E para extrair/aplicar, F para ativar, R para reiniciar, ou toque nos prompts.

O instalador P01 herdado nesta branch é um snapshot histórico; NÃO o use para instalar P02. O instalador P02 cria uma pasta BreakReality em cada serviço e os cinco scripts; não sobrescreve um projeto existente. Regenere o snapshot quando alterar código-fonte.

## Como combinar
Extraia uma propriedade e aplique na bancada própria. Extraia uma segunda propriedade diferente (aguarde 2 s de recarga) e aplique. O HUD deve mostrar 2/2 e o nome do par. Ative com F depois da recarga. Para testar outra combinação ou voltar a uma propriedade, reinicie com R. Duplicatas e a terceira propriedade são recusadas sem alterar a receita aplicada. Valores e cores são provisórios.

## Alternativa manual / Rojo
Crie ModuleScripts Properties e Combinations na pasta ReplicatedStorage/BreakReality; ModuleScript PhysicsEffects e Script Prototype na pasta ServerScriptService/BreakReality; LocalScript HUD na pasta StarterPlayer/StarterPlayerScripts/BreakReality. Use os arquivos correspondentes de src. Desabilite o SpawnLocation padrão da Baseplate. Ou utilize Rojo com default.project.json somente em computador autorizado. Nunca publique automaticamente.

## Status e limites
Lógica pura testada via Lua 5.4 com adaptadores; Studio e compilação Luau nativa ainda pendentes. P01/P02 são experimentais. Sem PvP, economia, salvamento, compras, desafios ou outras propriedades nesta etapa. O limite de 8 bancadas, cores, impulso e duração não são parâmetros finais. Orçamento adicional R$ 0. Não inclua credenciais. Não faça merge antes de validar e obter aprovação.
