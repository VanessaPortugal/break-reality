# P05 — testes reais e regressões
Todos os casos abaixo estão PENDENTES no Studio. Validar CI P05 primeiro, abrir RBXLX local ou Baseplate nova com INSTALL_P05. Sem publicar. Use dois clientes R15; repita TESTES.md, TESTES_P02.md, TESTES_P03.md e TESTES_P04.md.

| ID | Procedimento | Aceite |
|---|---|---|
| P05-01 | Instalar cumulativo e executar TEST_P05 no modo edição | 16 scripts, 12 módulos, 6 receitas de física; smoke OK |
| P05-02 | Entrar com jogador novo e abrir inventário | Nível 1, 0 XP/créditos, três propriedades não descobertas, cinco desafios pendentes |
| P05-03 | Extrair Elasticidade perto do núcleo | Descoberta, seleção e desafio inicial: 35 XP e 5 créditos |
| P05-04 | Repetir extração após recarga | Nenhum XP/crédito adicional |
| P05-05 | Aplicar ao próprio cubo e ativar | Primeiro experimento concluído; Antigravidade desbloqueada, 90 XP e 15 créditos se seguiu o roteiro |
| P05-06 | Ir ao terminal verde e investigar | Propulsão desbloqueada e 140 XP/25 créditos nesse roteiro |
| P05-07 | Repetir terminal ou acionar de longe | Sem duplicação ou recompensa distante |
| P05-08 | Equipar propriedade desbloqueada via inventário, aplicar na bancada | Seleção sincronizada no HUD e efeito normal |
| P05-09 | Equipar propriedade bloqueada, ID desconhecido ou enviar argumentos extra | Recusa sem modificação de perfil |
| P05-10 | Montar Elasticidade+Antigravidade nas duas ordens | Uma receita canônica, 215 XP/40 créditos na primeira |
| P05-11 | Ativar combinação após cooldown | Desafio final; 275 XP/60 créditos |
| P05-12 | Registrar dois pares restantes | 325 XP, nível 4, 60 créditos; repetir não aumenta |
| P05-13 | Explorar terminal antes de extrair | Propulsão e primeiro desafio; 70 XP/15 créditos |
| P05-14 | Extrair as três em ordens diversas | Mesmas recompensas totais, sem bloqueio indevido |
| P05-15 | Reiniciar bancada e morrer/respawn | Cubo e seleção limpos; inventário/ledger preservados na sessão |
| P05-16 | Dois clientes simultâneos | Descobertas e recompensas isoladas; não é possível equipar pelo outro |
| P05-17 | Forjar RemoteEvent grant/XP/recipe, tipo errado, spam, alvo extra | Somente equip conhecido e já descoberto é permitido |
| P05-18 | Entrar na arena com perfil novo vs completo | Mesmo kit gratuito, seis receitas, mesmos limites; sem bônus competitivo |
| P05-19 | Tentar equipar/investigar durante duelo ou ragdoll P03 | Bloqueado, painel fecha; sem grant/seleção indevida |
| P05-20 | Testar pads P03 sem descobertas | Autorreação preservada, nenhum XP de combate |
| P05-21 | Desconectar/reentrar | Perfil descartado como esperado nesta etapa; sem DataStore |
| P05-22 | Abrir/fechar inventário por I/toque, rolar em tela pequena e gamepad | Conteúdo legível e acesso aos botões; verificar interferência no controle |
| P05-23 | Verificar BR_VisualKey, BR_RecipeKey e BR_EffectPulse | Metadados estáveis; pulse só em ativação bem-sucedida |
| P05-24 | Ciclos repetidos, reset, morte, multiplayer e monitor de FPS | Sem erro no Output, duplicações, vazamentos ou regressão dos sistemas anteriores |
| P05-25 | Simular terminal destruído, bancada indisponível e falha de efeito | Nenhum grant indevido; feedback seguro |
| P05-26 | Abrir place Rojo P05 local e repetir testes | Árvore e conteúdo corretos, sem publicação |

Registrar commit, dispositivo, resultado e logs. Gate: nenhuma regressão bloqueadora, recompensas idempotentes e arena independente. Mocks e CI não substituem testes reais. Meta 30 FPS em aparelho modesto, ainda não comprovada.
