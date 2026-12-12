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

Registrar: versão, dispositivo, horário, resultado real, logs, passos de reprodução. Nenhum teste foi executado no Studio nesta entrega. Ajustar a distribuição de prompts se a interface sobrepor botões; validar recuperação de objetos e colisões entre estações antes de expandir.
