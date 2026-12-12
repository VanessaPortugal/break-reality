# CI P08 — validação offline e build
Template desativado: .github/workflows/p08-ci.yml.disabled. Checkout fixo: 4c1e2e619d17d97c6f01d8ac6367c01ed227a05d. Ativar somente após aprovação explícita, verificação de franquia e bloqueio de gastos. Confirmação confirm_zero_spend e BR_CI_APPROVED; sem push/PR triggers. Não mudar main nem mesclar branches experimentais.

Luau 0.700 e Rojo 7.5.1, runner Ubuntu padrão, timeout de 10 min, compilação completa de src/tools/tests, análise estática de regras puras, seis suites nativas, onze suites Lua 5.4 incluindo ciclo de vida e integração de inventário, igualdade do instalador e mapeamento, build e XML de BREAK_REALITY_P08.rbxlx, limite de 5 MiB, retenção um dia. Sem publicação, credenciais Roblox ou DataStore real.

Evidência atual: 47 regras de persistência + 13 ciclo de vida + 28 inventário = 88 verificações Lua 5.4, hashes conferidos, 29/29 instalador, 23 módulos, 44 referências. Native Luau e Rojo P08 ainda não rodaram. Nenhum RBXLX P08 gerado.
