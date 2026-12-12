# CI e Roblox Open Cloud — política R$ 0,00 (12/12/2026)

## Estado desta entrega
Templates .github/workflows/p03-ci.yml.disabled e open-cloud.yml.disabled não são workflows registrados (extensão desativada). Nenhum gatilho, runner, cache, upload de artifact ou chamada Roblox foi executado. A main e as branches anteriores permanecem intactas. A variável BR_CI_APPROVED não foi criada/ativada. Não há secrets, tokens, IDs de lugares ou credenciais.
O conector GitHub não permitiu consultar o endpoint de faturamento pessoal. A franquia efetivamente disponível e o bloqueio de excedentes da conta não foram verificados. Por isso a execução está proibida até aprovação.

## Franquia de referência, não saldo da conta
Segundo a documentação oficial atual, GitHub Free: US$ 12 de compute incluído/mês e 500 MB de storage de artifacts compartilhado com Packages. Linux standard 2-core: US$ 0,006/min de compute, equivalentes a 2.000 min se todo o crédito estiver disponível e nenhuma outra SKU consumir o saldo. O plano pode ser diferente, e armazenamento é cobrado por tempo de permanência. Sem método de pagamento válido o GitHub bloqueia compute ao esgotar franquia; com pagamento válido, confirmar orçamento com bloqueio efetivo do excedente, incluindo armazenamento e caches. Alertas não são bloqueio.
Limite configurado no template: um job Linux standard por vez, timeout 10 min, sem matriz, cache ou schedule; estimativa máxima nominal de compute por execução de 10 min = US$ 0,06 do incluído, não garantia de custo zero. Artifact .rbxlx até 5 MiB, retenção 1 dia. Não habilitar larger runners, Codespaces, serviços pagos ou publicação.
Fontes:
https://docs.github.com/en/billing/concepts/product-billing/github-actions
https://docs.github.com/en/billing/how-tos/set-up-budgets
https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow

## Gate obrigatório antes de habilitar
1. Confirmar plano e saldo de compute/storage em Billing & licensing > Usage (conta pessoal).
2. Confirmar bloqueio de gasto adicional (ausência de método de pagamento válido ou controle efetivo de US$ 0 de excedente para todas as SKUs pertinentes, com Stop usage enabled quando aplicável). Se indisponível ou duvidoso, manter desativado. Não remover pagamento de outros serviços sem autorização.
3. Só após autorização: renomear template offline para .yml; ativar BR_CI_APPROVED=true e confirmar input manual. workflow_dispatch precisa existir no branch padrão; não alterar main agora. Futuramente aprovar PR exclusivamente de CI ou outra estratégia autorizada de ativação. Nunca usar push/PR/schedule automático antes da aprovação. Não ativar template Open Cloud.
4. Verificar integridade do download Rojo (release API não disponibiliza digest para v7.5.1); Luau 0.700 possui SHA-256 confirmado via API oficial e pin no template. Versões são deliberadamente fixadas, não alegação de últimas. Dependências gratuitas, baixadas apenas no runner efêmero; nenhuma instalação no PC.
5. Rodar apenas uma vez, conferir uso real, retirar artifact após download se desejado; desligar BR_CI_APPROVED após uso.

## Pipeline offline (preparado, não executado)
Luau 0.700: luau-compile em todos os .luau de src, tools e tests, incluindo módulos engine-dependent; valida sintaxe/compilação, não API Roblox. luau-analyze apenas ImpactRules e teste CLI, pois o analisador standalone não possui todo o ambiente/tipos Roblox. Luau nativo testa política numérica real (sem engine). Lua 5.4 executa 4 harnesses de regressão com mocks, inclusive 138 assertions já executadas fora do Actions nesta revisão. Python verifica os módulos, árvore JSON e igualdade do instalador; Rojo v7.5.1 gera dist/BREAK_REALITY_P03.rbxlx e valida XML, classe, nome e código embutido. Artifact só após checks. Arquivo .rbxlx ainda NÃO foi gerado. Abrirá no Studio; mapa gerado em Play.
O smoke tools/TEST_P03.luau exige DataModel Roblox real, verifica carregamento dos 7 módulos, 6 receitas e guardas; preparado mas não executado. Testes manuais de física, rig, rede, input/câmera e FPS permanecem.
Releases:
https://github.com/luau-lang/luau/releases/tag/0.700
https://github.com/rojo-rbx/rojo/releases/tag/v7.5.1

## Roblox Open Cloud Luau Execution
API oficial estável permite tarefas Luau headless em uma versão de um place, com APIs do motor e logs. Documentação informa até 5 minutos por tarefa e 10 concorrentes por place; são limites técnicos, não comprovação de gratuidade. Não encontrei garantia oficial suficiente de custo zero para nossa conta/uso. Sem chamadas até verificar política, limites e autorização de experiência privada de teste.
Endpoints documentados (não chamados):
POST /cloud/v2/universes/{universe_id}/places/{place_id}/versions/{version_id}/luau-execution-session-tasks
GET /cloud/v2/universes/{universe_id}/places/{place_id}/versions/{version_id}/luau-execution-sessions/{session_id}/tasks/{task_id}
GET mesmo caminho + /logs
Planejamento: versão de teste isolada e previamente autorizada, sem dados de produção, scope mínimo de execução/leitura de tarefas e logs, chave em GitHub Actions Secrets ou credencial oficial autorizada (nunca no chat/código); enviar apenas smoke revisado e consultar estado/log com timeout, sem retry ilimitado. Não conceder permissão de publicação, monetização, DataStore ou uploads para este smoke. Para testar versão nova, será necessário aprovar o processo de disponibilizar o build em place de teste Roblox; não faremos isso nesta etapa. O exemplo oficial de CI/CD de 2024 é arquivado e inclui upload/deploy; não copiar a publicação automática. open-cloud.yml.disabled é deliberadamente um esqueleto hard-blocked sem chamadas de API, não um integrador operacional. Não substitui Studio multiplayer, cliente, mobile ou testes de física observável.
Fontes:
https://create.roblox.com/docs/cloud/reference/features/luau-execution
https://create.roblox.com/docs/projects/file-based-workflows
https://github.com/Roblox/place-ci-cd-demo
https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint
