# Testes P01 — pendentes de execução

| ID | Procedimento | Resultado esperado |
|---|---|---|
| 01 | Play e entrar no laboratório | HUD mostra número da bancada e cenário aparece |
| 02 | Extrair um núcleo e aplicar na bancada própria | HUD atualiza; cubo muda de cor |
| 03 | Ativar Elasticidade | Cubo quica; não acumula velocidade de ativações anteriores |
| 04 | Ativar Antigravidade | Cubo sobe temporariamente e volta a sofrer gravidade normal |
| 05 | Ativar Propulsão | Cubo é impulsionado para a frente |
| 06 | Acionar repetidamente | Recarga impede ativações consecutivas |
| 07 | Tentar interagir de longe | Ação recusada; sem alteração de estado |
| 08 | Reiniciar bancada | Cubo retorna ao início; propriedades e efeitos removidos |
| 09 | Start Server com dois jogadores | Cada jogador controla apenas sua estação; ambos veem efeitos |
| 10 | Morrer/reentrar e sair | Estado temporário reinicia e estação é liberada ao sair |
| 11 | Emulação mobile | Prompts e HUD acessíveis; sem sobreposição impeditiva |

Registrar: versão, dispositivo, horário, resultado real, logs, passos de reprodução. Nenhum teste foi executado no Studio nesta entrega. A distribuição dos prompts e a recuperação foram alteradas, mas precisam de validação real. Nenhum teste de execução ou compilação Luau/Rojo foi realizado.

## Regressões adicionais (pendentes)
- 12: extrair, ativar, resetar e tentar extrair antes de 2 s; deve recusar.
- 13: tentar operar bancada alheia e repetir rapidamente os prompts; nenhum estado alheio muda.
- 14: provocar fuga do cubo dos limites; deve retornar e limpar a propriedade.
- 15: morrer durante antigravidade; força removida e cubo restaurado.
- 16: verificar toque em cada controle, gamepad e HUD em tela pequena.
- 17: testar 9 jogadores e saída de um titular; vaga redistribuída (se ambiente permitir).
- 18: instalar em Baseplate nova via Command Bar, salvar localmente, reabrir e Play.
- 19: validar Rojo build em ambiente autorizado, sem publicar.
- 20: testar spawn inicial, colisões com avatar e plataforma, FPS e latência de dois clientes.

