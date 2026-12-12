# BREAK REALITY — P01

Protótipo de transferência de propriedades físicas. Código original inicial, sem dependências de serviços pagos. Revisado estaticamente, ainda não executado no Roblox Studio; nenhuma promessa de funcionamento ou desempenho.

## Estrutura
- `default.project.json`: mapeamento para Rojo (opcional, usar somente no computador autorizado).
- `src/shared/Properties.luau`: catálogo de três propriedades.
- `src/server/Prototype.server.luau`: geração do laboratório, estações individuais e efeitos físicos.
- `src/client/HUD.client.luau`: interface de status.
- `docs/TESTES.md`: roteiro de validação.

## Executar em casa — opção mais simples, sem Rojo
1. Abra uma Baseplate NOVA no Roblox Studio, em modo de edição (não Play).
2. Abra `tools/INSTALL_P01.luau` nesta branch e copie todo o conteúdo pelo botão Raw ou copiar do GitHub.
3. No Studio, abra View > Command Bar, cole o conteúdo integral e pressione Enter. Confira a mensagem de instalação no Output.
4. Salve localmente (Save to File), sem publicar. Clique Play. O instalador cria os três scripts e desabilita o spawn padrão; o laboratório é gerado durante Play.
5. Execute `docs/TESTES.md`. Use E para extrair/aplicar, F para ativar, R para reiniciar; no celular, toque nos prompts.

O instalador é um snapshot dos três arquivos de código desta revisão; regenere-o quando alterar qualquer um deles. Não execute durante Play nem em um mapa existente.

## Alternativa manual, sem Rojo
1. Abra uma Baseplate nova no Roblox Studio. Salve localmente; não publique ainda.
2. Em ReplicatedStorage, crie uma Folder `BreakReality` e dentro um ModuleScript `Properties`. Substitua seu conteúdo pelo arquivo `src/shared/Properties.luau`.
3. Em ServerScriptService, crie um Script `Prototype` e cole `src/server/Prototype.server.luau`.
4. Em StarterPlayer > StarterPlayerScripts, crie um LocalScript `HUD` e cole `src/client/HUD.client.luau`.
5. Clique Play. Use os prompts (E extrair/aplicar, F ativar, R reiniciar; toque no celular). Procure sua bancada pelo número no HUD. Abra Output e observe erros.
6. Execute o roteiro de testes antes de avançar. O mapa é gerado em tempo de execução e desaparece ao parar.

Opcional: sincronizar o projeto com Rojo usando `default.project.json` depois de configurar a ferramenta no computador pessoal.

## Restrições
Orçamento adicional R$ 0; nenhum asset pago; sem publicação, instalação ou gastos no computador de trabalho. Não coloque tokens, senhas ou chaves no repositório. PvP, combinações, persistência e monetização são etapas posteriores. P01 comporta até oito bancadas de teste, não define a capacidade final do jogo.
