# BREAK REALITY — P03 experimental
Protótipo cumulativo P01/P02/P03. Não publicado. P01/P02 ainda aguardam testes reais, P03 desenvolvido em branch isolada. Sem PvP, despesas, Codex ou serviços pagos.

## Instalação no Studio sem Rojo
Em uma Baseplate NOVA local, modo edição, copie integralmente tools/INSTALL_P03.luau na Command Bar, pressione Enter, salve localmente. O instalador cria 9 scripts em 3 pastas. Não usar em projeto existente e não publicar. Utilize avatar R15. Clique Play para gerar o mapa. Para validar P01/P02 separadamente, use seus respectivos instaladores históricos nas branches correspondentes.
Opcional antes de Play: tools/TEST_P03.luau na Command Bar verifica carregamento de 7 módulos e 6 receitas em engine real; ainda não executado.

## Jogar
E extrai/aplica, F ativa, R reinicia; toque nos prompts no mobile. Duas propriedades distintas por cubo; duplicatas/terceira recusadas. Caminhe para o fundo do laboratório, siga a faixa verde até a área experimental. E nos pads coloridos para testar impacto próprio ou atravesse o bumper. O pad Receita da bancada usa a combinação aplicada no seu cubo. Ragdoll temporário com recuperação automática e proteção contra repetição. Spawn/laboratório protegidos; não há PvP.

## Estrutura
- src/shared: Properties, Combinations.
- src/server: Prototype, PhysicsEffects, ImpactRules, RagdollService, KnockbackService, ImpactService.
- src/client: HUD.
- tools: instaladores P01/P02 históricos, INSTALL_P03 e testes Studio.
- tests: mocks Lua 5.4 e teste CLI Luau preparado.
- ci/validate_build.py: validação estrutural e XML.
- .github/workflows/*.yml.disabled: templates INATIVOS; não executar/renomear sem autorização e verificação do bloqueio financeiro.
- default.project.json: Rojo preservado.

## Testes
138 assertions em Lua 5.4 com mocks aprovadas (53 regressões P02 e 85 P03); engine/compilação Luau/build Rojo/GitHub Actions/Open Cloud ainda não executados. Consulte docs/AUDITORIA_P03.md, docs/TESTES_P03.md e docs/CI_ZERO_SPEND.md. Nenhum merge ou publicação antes dos gates. Use somente ferramentas gratuitas e ativos originais/licenciados. Não solicite nem grave credenciais.
