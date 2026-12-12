# BREAK REALITY — P01

Protótipo de transferência de propriedades físicas. Código original inicial, sem dependências de serviços pagos. Ainda não executado no Roblox Studio; nenhuma promessa de funcionamento ou desempenho.

## Estrutura
- `default.project.json`: mapeamento para Rojo (opcional, usar somente no computador autorizado).
- `src/shared/Properties.luau`: catálogo de três propriedades.
- `src/server/Prototype.server.luau`: geração do laboratório, estações individuais e efeitos físicos.
- `src/client/HUD.client.luau`: interface de status.
- `docs/TESTES.md`: roteiro de validação.

## Executar em casa, sem Rojo se preferir
1. Abra uma Baseplate nova no Roblox Studio. Salve localmente; não publique ainda.
2. Em ReplicatedStorage, crie uma Folder `BreakReality` e dentro um ModuleScript `Properties`. Substitua seu conteúdo pelo arquivo `src/shared/Properties.luau`.
3. Em ServerScriptService, crie um Script `Prototype` e cole `src/server/Prototype.server.luau`.
4. Em StarterPlayer > StarterPlayerScripts, crie um LocalScript `HUD` e cole `src/client/HUD.client.luau`.
5. Clique Play. Use os prompts (E extrair/aplicar, F ativar, R reiniciar; toque no celular). Procure sua bancada pelo número no HUD. Abra Output e observe erros.
6. Execute o roteiro de testes antes de avançar. O mapa é gerado em tempo de execução e desaparece ao parar.

Opcional: sincronizar o projeto com Rojo usando `default.project.json` depois de configurar a ferramenta no computador pessoal.

## Restrições
Orçamento adicional R$ 0; nenhum asset pago; sem publicação, instalação ou gastos no computador de trabalho. Não coloque tokens, senhas ou chaves no repositório. PvP, combinações, persistência e monetização são etapas posteriores. P01 comporta até oito bancadas de teste, não define a capacidade final do jogo.
