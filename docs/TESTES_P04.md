# P04 — roteiro de testes reais no Roblox Studio

Estado: todos os itens abaixo PENDENTES (não executados). Validar build P04 em CI primeiro, depois abrir arquivo .rbxlx local ou usar INSTALL_P04 em Baseplate nova. Não publicar. Usar Test > Server & Clients com 2 clientes R15; testar 3 clientes para isolamento. Repetir roteiro P01/P02/P03.

| ID | Procedimento | Aceite |
|---|---|---|
| 01 | Instalar cumulativo e executar TEST_P04 na Command Bar em modo edição | 9 módulos/6 receitas, 12 scripts instalados, smoke OK |
| 02 | Play, caminhar e usar laboratório sem entrar na fila | P01/P02/P03 continuam utilizáveis; nenhum ataque PvP |
| 03 | Cliente A entra no portal, B não consente | A aguarda, B não é teleportado; A pode cancelar |
| 04 | A afasta-se do portal antes de B entrar | Fila cancelada e nenhum duelo forçado |
| 05 | A e B entram perto do portal | Ambos são teleportados à plataforma; round 1, placar 0–0 |
| 06 | Tentar ataques durante 3 s iniciais | Nenhum impacto em ambos |
| 07 | Após proteção, atacar distante e depois próximo | Rejeição fora do alcance; ataque próximo produz impulso |
| 08 | Alternar Q/controle/poder em cada cliente | Seis receitas iguais, sem alterar bancada |
| 09 | Atacar com cada poder individual e combinação | Perfil correto, impulso direcional, sem dano intencional |
| 10 | Repetir impacto, atacar durante ragdoll e recuperação | Recarga e imunidade respeitadas, sem acumulação |
| 11 | Derrubar B fora da plataforma | A recebe exatamente um ponto; ambos retornam para round seguinte |
| 12 | A vence dois rounds | Final antecipado, resultado correto, retorno ao portal |
| 13 | A e B vencem um round; terceiro define vencedor | Placar correto e final sem round extra |
| 14 | Ambos saem no mesmo tick; outro round expira com ambos dentro | Empate sem pontos; máximo três rounds |
| 15 | B desiste ou desconecta no meio de impacto | A vence por abandono; limpeza e retorno seguros |
| 16 | Reset/morte/troca de personagem durante duelo | Partida encerra e não atinge o avatar novo; respawn seguro |
| 17 | C tenta entrar durante partida ou envia attack/cycle/leave indevidos | Arena ocupada; nenhuma interferência nem alteração de placar |
| 18 | Forjar RemoteEvent com alvo, receita ou força extra, tipos inválidos, spam | Ignorado; somente intenções autorizadas |
| 19 | Tentar ações P01/P02/P03 enquanto duelando | Nenhum efeito externo; laboratório permanece protegido |
| 20 | Tentar acessar arena sem fila por deslocamento | Retorno ao portal; não participante não sofre/causa impacto |
| 21 | R15 legado e AnimationConstraint atualizado, acessórios/avatares variados | Juntas, grupos, ownership e estado restaurados ou recusa segura |
| 22 | Teclado Q/G/L, toque e gamepad; sair e reentrar | HUD legível, botões não bloqueiam controle, resultado temporário |
| 23 | Vários duelos sucessivos, 2–3 clientes e latência simulada | Sem vazamentos, travamentos, erro de Output ou placar duplicado |
| 24 | Regressão completa dos roteiros P01–P03; testar FPS e memória | Sem regressão observável; registrar dispositivo/latência e medições |

Registrar commit, resultados, logs e defeitos com passos para reproduzir. Política/compilação/mock não validam execução engine. Alvo provisório de 30 FPS em dispositivo modesto, sem alegar atingido. PvP permanece experimental até aprovação.
