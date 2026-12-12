# P02 — revisão técnica (12/12/2026)

Base: dev/p01-audit. P01 não aprovado em Studio. Esta branch é experimental e não deve ser mesclada até aprovação humana. Escopo autorizado: combinação das três propriedades iniciais. Sem despesas, Codex, instalações ou publicação.

## Resultados obtidos
- 37 assertions da lógica pura executadas em Lua 5.4 disponível no ambiente de revisão, com mocks de Color3, require e funções table do Luau. Foi conferido o Git blob SHA dos módulos Properties e Combinations e do teste TEST_P02 antes de executar. Apenas a sintaxe += do contador do teste foi adaptada. table.freeze é um no-op no mock.
- 16 assertions adicionais executadas em Lua 5.4 com objetos e agendamento simulados, sobre PhysicsEffects conferido pelo Git blob SHA. Adaptadas as duas construções específicas de Luau (+= e iteração generalizada). Verificaram ciclo de força, propriedade elástica, impulso, callback antigo, reset e falha simulada de ownership.
- Total: 53 assertions aprovadas no ambiente simulado, não em Roblox. Os harnesses equivalentes e portáveis estão em tests/recipe_mock.lua e tests/physics_mock.lua. Se Lua 5.4 já estiver instalado em ambiente autorizado, executar da raiz: lua5.4 tests/recipe_mock.lua e lua5.4 tests/physics_mock.lua. Não instalar apenas para isso.
- Readback GitHub: 5/5 scripts embutidos no instalador idênticos ao código-fonte; nomes, tipos e serviços conferidos. JSON Rojo analisado e os três mapeamentos preservados; não é build Rojo.
- Conferidos os requires dos novos módulos, atributos escritos no servidor e lidos pelo HUD, guards de proprietário/alcance/cooldown e ausência da antiga função de física duplicada. Revisão manual dos fluxos de reset, aplicação, ativação, saída e recuperação.

## Decisões e limites
- Aplicar passa a adicionar uma propriedade distinta até 2 slots; para substituir a receita, usar reset. Duplicata/terceira são recusadas sem interromper efeito existente.
- Três pares implementados, embora GDD exija ao menos dois testados em Studio. Nenhum par está aprovado para release.
- Receitas provisórias (velocidade inicial em studs/s, antes de colisões): Salto flutuante (12 vertical, 0 frente, 1,6 s de compensação de gravidade, elasticidade); Ricochete (48, 32, sem compensação, elasticidade); Voo curto (11, 18, 1,8 s, sem elasticidade). Mantidas receitas individuais P01.
- Uma única força temporária por ativação. No par elástico, a força expira sem apagar o quique; reset/reaplicação invalida callbacks antigos. Teto de velocidade de 90 em monitor 10 Hz, não limite contínuo por frame.
- Limitações P01 ainda aplicáveis: prompts nativos e visibilidade mobile, distância da bancada, posição de spawn, possibilidade de manipulação de movimento do avatar, colisão de avatares aguardando bancada e estabilidade física. O mapa e a plataforma não constituem um desafio completo; adiado.
- Não houve compilação Luau nativa, execução Roblox Studio, build Rojo, emulação mobile, benchmark ou teste multiplayer. Os mocks não validam APIs, timing real, densidade/massa efetiva, restituição de colisão, network ownership real ou desempenho. Conferir docs/TESTES.md e docs/TESTES_P02.md antes de avançar. Sem merge na main ou P01.
