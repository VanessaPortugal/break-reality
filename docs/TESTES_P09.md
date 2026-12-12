# P09 — novo playtest | roteiro de aprovação

**Todos os testes reais abaixo estão pendentes.** Primeiro validar CI autorizada e abrir o RBXLX local ou Baseplate nova: Command Bar em modo edição, INSTALL_P09.luau, TEST_P09.luau. Play R15. Não publicar, não habilitar Studio Access to API Services. D.LIVE_ENABLED=false. Não substituir scripts padrão. Registrar revisão do build, Studio, dispositivo, FPS/memória e Output.

## Bloco A — prioridade: primeiro experimento

| Caso | Ação | Aceite obrigatório |
|---|---|---|
| A01 | Iniciar, continuar, caminhar pela ponte | Menu fecha, câmera retorna, caminho legível |
| A02 | Aproximar núcleo verde | Nome Elasticidade e único prompt E/X/toque; sem bloco de outra bancada |
| A03 | Extrair | Seleção e inventário atualizam, guia aponta bancada própria |
| A04 | Aproximar bancada própria | Número/nome visíveis, Aplicar disponível; outras 7 bancadas não oferecem controles |
| A05 | Aplicar | Cubo recebe propriedade e guia passa para Ativar |
| A06 | Ativar F/Y/toque | Efeito visível e física confirmada, guia conclui; recarga respeitada |
| A07 | Reset e repetir; adicionar outra propriedade | Todas 6 receitas, fluxo sem duplicação, reiniciar acessível |
| A08 | Testar 8 jogadores/estações | Sem sobreposição prejudicial, sem ação em propriedade alheia, sem cruzamento visual impeditivo |

## Bloco B — controles e acessibilidade

| Caso | Ação | Aceite obrigatório |
|---|---|---|
| B01 | F9 > Action Bindings; Output [BR P09] INPUT AUDIT; Input Action Manager | Registrar bindings reais de PlayerModule/CameraModule/CoreGui/IAS/CAS; nenhum override novo |
| B02 | I e O, mouse scroll, WASD, salto, Esc, chat, backpack | Controles nativos continuam funcionais, B somente abre inventário |
| B03 | Digitar B/M/K/E/F/R em chat/caixa de texto | Nenhum acionamento indevido |
| B04 | Pesquisa e Guia via barra | Sempre acessíveis em exploração; modais fecham corretamente |
| B05 | 960x540, 1280x720, telefone estreito/paisagem/retrato | CoreUISafeInsets, controles nativos livres, botões >=44px, textos legíveis |
| B06 | Gamepad real/emulado | Seleção de UI, X/Y/L2 prompts; B não reinicia nem abandona duelo; saída pelo botão |
| B07 | Menu no spawn, reduzido, movimento, respawn | Scriptable apenas spawn, restauração de camera/subject; sem alteração de saúde ou posição |
| B08 | Menu em laboratório, fila, duelo e ragdoll | Sem câmera cinematográfica fora do spawn; não evade ataque nem ring-out |
| B09 | Gráficos baixo/médio/alto | Núcleos, reator, iluminação essencial, sinalização e estações identificáveis no baixo |

## Bloco C — segurança e regressão

| Caso | Ação | Aceite obrigatório |
|---|---|---|
| C01 | Trigger de prompt distante/desabilitado/alheio | Recusa no servidor, nenhuma recompensa |
| C02 | Remotes com ação/tipo/argumento/alvo extra inválidos | Sem mudança de inventário, XP, créditos, placar |
| C03 | Spam de ações, reset e terminal | Limites e ledger mantidos, nenhum grant repetido |
| C04 | Teleporte brusco e movimento sustentado anômalo em cenário isolado | Ação recusada, correção conservadora fora de competição quando aplicável |
| C05 | Latência artificial, salto, corrida, quedas, respawn | Nenhuma correção injusta ou bloqueio persistente de ação legítima |
| C06 | Ragdoll e impulsos P03, recuperação e queda | Exceções apenas autorizadas; sem interferência de monitor |
| C07 | Arena 1x1, ring-out, proteção, resultado, saída | Regras P04 intactas; sem teleporte corretivo competitivo |
| C08 | Manipulação física de cubo e limites | Autoridade servidor, recuperação de estados e teto de velocidade |
| C09 | Persistência mock, desconexão e retorno | Nenhum DataStore real, regressões P08 aprovadas |
| C10 | Sessão de 30 minutos, 8 clientes e ciclos de respawn | Sem aumento contínuo de instâncias/conexões, registrar memória, FPS e ping |

## Bloco D — fidelidade visual (não substituível por CI)
Comparar captura real, na mesma sequência, com ART002 e ART003:
1. Entrada vista do spawn, composição do laboratório e reator ao longe.
2. Vista frontal da ponte: silhuetas, pórticos, setas e paleta.
3. Laboratório: reator suspenso, vidro, pisos, vigas, âmbar/ciano/violeta, iluminação e leitura de volumes.
4. Close de cada núcleo, console, monitor, cubo e bancada numerada.
5. Vista de dois jogadores com prompts e HUD em modo baixo; repetir em médio/alto.
6. Arena 40x40, treinamento, bordas, passagens e zonas protegidas.
7. Menu desktop e mobile, inventário e guia com UI nativa preservada.
Registrar screenshots, contagem estática real, FPS, tempo de quadro, memória e problemas. Aprovação visual requer comparação humana; ART002/003 são conceitos, não capturas do jogo. Reprovar se objetos forem visualmente indistinguíveis, se elementos se atravessarem de modo perturbador, se decoração cobrir física, se HUD conflitar ou se modo baixo descaracterizar o jogo. Corrigir antes da P10. Meta inicial 30 FPS em hardware modesto, não medida.

Automação offline: 129 +16 asserts aprovados em Lua 5.4; restantes suites, análise Luau, Rojo e Play pendentes.
