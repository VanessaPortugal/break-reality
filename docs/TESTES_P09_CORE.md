# Checklist do Pietro — Roblox Studio local

Revisão técnica: 49cafc6c3074034aa9e284e3947f9663fb33d6ef. Não publicar; não habilitar acesso a DataStore/API de produção.

## Preparação
- [ ] Abrir Baseplate NOVA/local. Em Edit mode, colar/executar tools/INSTALL_P09_CORE.luau na Command Bar. Não aplicar sobre a P09A instalada.
- [ ] Conferir Workspace: StreamingEnabled=true, StreamingMinRadius=64, StreamingTargetRadius=256. Se a Command Bar não permitiu a alteração, configurar Properties em Edit mode.
- [ ] Executar tools/TEST_P09_CORE.luau em Edit mode. Registrar BR_P09_CORE_ENGINE_SMOKE_OK (31 módulos, 6 receitas) ou o erro integral.
- [ ] Em Test, iniciar servidor local com 2 clientes. Identificar A e B; manter Output do servidor visível.
- [ ] Repetir tutorial, extração/aplicação/ativação, combinação, inventário B e progressão nos dois clientes. I/O, movimento, câmera e CoreGui originais continuam normais. Conferir que A não recebe recompensas de B.

## PvP com dois clientes
- [ ] A entra na fila; B permanece fora; A cancela. Nenhum teleporte/XP indevido.
- [ ] A e B entram na fila; observar preparação, entrada e mesmo round/placar; confirmar piso carregado. Cancelar antes da entrada deve manter posição.
- [ ] Alternar os seis poderes; atacar em alcance, testar cooldown, ragdoll, proteção inicial e recuperação. Testar ataque fora do alcance.
- [ ] Forçar ring-out por ação normal; placar consistente em A e B, resultado com perspectiva individual, vitória em dois pontos ou fim de três rounds.
- [ ] Testar empate/timeout; queda e recuperação; desistência durante fila, preparação e combate; desconexão/respawn de um participante; outro retorna ao mapa. Reentrar em novo duelo sem estado residual.
- [ ] Com 3 clientes, testar terceiro no portão enquanto ocupado; não entra em duelo em andamento, nem interfere nas recompensas. Testar laboratório e treino fora do combate.
- [ ] Repetir com simulação de rede do Studio (latência moderada e alta). Caminhada, saltos, quedas, impulso e teleporte legítimos não devem produzir bloqueio persistente. Anotar qualquer falso positivo com horário.
- [ ] Teste defensivo exclusivamente no servidor local: interação distante/fora do estado, objeto de outro jogador, solicitações duplicadas/atrasadas; não aceitar alvo/receita/XP impostos pelo cliente.

## Capacidade, streaming e dispositivos
- [ ] Testar 8 clientes se a máquina permitir, depois um nono: oito bancadas únicas, fila FIFO, saída libera a vaga. Se indisponível, marcar capacidade real pendente.
- [ ] Testar com streaming ligado: atravessar regiões e retornar; prompts voltam, tutorial não perde receita, sem quedas através de piso persistente.
- [ ] Repetir com emulador de toque e gamepad; confirmar B/GUI, E/F/R e ações PvP, zoom nativo I/O e ausência de sobreposição.
- [ ] Registrar FPS, memória cliente/servidor, tempo de carregamento e erros, nas três qualidades, antes/depois de 10 duelos. Não presumir redução sem números.
- [ ] Confirmar que o armazenamento é isolado em memória, sem DataStore real. Encerrar teste e reiniciar para validar ausência de dados cruzados de sessões sintéticas.

## ART008 (quando aprovado; não executar integração agora)
- [ ] Importação local revisada; script/constraint/prompt rejeitado, clone sem colisor. Duas regiões simultâneas; unload quando todos se afastam; retorno carrega novamente.
- [ ] Verificar iluminação, qualidade, colisores persistentes, memória, FPS e UI com os modelos definitivos. Testar novas coordenadas antes de liberar área.

Relatório: data, revisão, máquina/dispositivo, número de clientes, cenário, PASSOU/FALHOU/NÃO TESTADO, reprodução, captura/Output. Não considerar aprovado sem os gates de Studio e CI.
