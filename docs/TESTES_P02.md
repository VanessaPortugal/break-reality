# P02 — roteiro de testes e critérios de aceite

Todos os testes de Studio abaixo estão PENDENTES. Executar primeiro as regressões de docs/TESTES.md no P01 e depois no P02. GDD requer pelo menos dois pares validados; testar os três. Registrar versão/commit, dispositivo, resultado, passos, logs e defeitos. Não mesclar nem publicar.

| ID | Procedimento | Resultado esperado |
|---|---|---|
| P02-01 | Em Baseplate nova, instalar P02 no modo de edição e salvar/reabrir | Três pastas, cinco scripts; sem espera infinita ou erro de require |
| P02-02 | Executar tools/TEST_P02.luau na Command Bar | 37 assertions; sem erro; não substitui física |
| P02-03 | Extrair/aplicar Elasticidade e Antigravidade, ativar | Salto flutuante; força temporária 1,6 s; elasticidade permanece após remoção da força |
| P02-04 | Extrair/aplicar Elasticidade e Propulsão, ativar | Ricochete; impulso diagonal e quique observáveis |
| P02-05 | Extrair/aplicar Antigravidade e Propulsão, ativar | Voo curto; impulso direcional e força temporária 1,8 s; retorno da gravidade |
| P02-06 | Repetir os três pares na ordem inversa | Mesmo nome, parâmetros, flags e cor por par |
| P02-07 | Aplicar a mesma propriedade duas vezes | HUD mostra 1/2; sem duplicação; sem interromper efeito anterior |
| P02-08 | Aplicar terceira propriedade distinta com dois slots ocupados | Recusa e mantém par/efeito |
| P02-09 | Ativar sem aplicar ou fora do alcance | Sem efeito e sem alteração indevida |
| P02-10 | Ativar, aplicar outra propriedade ou reiniciar antes de a força expirar | Força antiga removida; callback anterior não altera novo efeito |
| P02-11 | Ativar novamente após cooldown, inclusive durante a antigravidade individual | Um conjunto de Attachment/VectorForce no máximo; sem acumular impulso |
| P02-12 | Reiniciar durante efeito; tentar burlar recarga | 0/2, cubo estacionado e força removida; recarga preservada |
| P02-13 | Morrer/sair durante efeito | Sem força órfã, estado limpo e vaga liberada |
| P02-14 | Jogadores simultâneos tentam ativar bancada alheia | Sem alteração alheia; cubos isolados; ownership servidor |
| P02-15 | Verificar três efeitos individuais | Mesmas receitas P01, sem regressão de função |
| P02-16 | Emulação touch, teclado, gamepad e telas pequenas | HUD legível, prompts acessíveis e feedback de duplicação/limite |
| P02-17 | Verificar velocidade, recuperação e plataforma | Impulso inicial limitado; monitor 90 studs/s em 10 Hz; cubo recuperado fora dos limites |
| P02-18 | Dois clientes, medir FPS/latência e verificar exploits de prompts | Meta 30 FPS em aparelho modesto; sem falhas ou abuso; não presumir segurança total |
| P02-19 | Build Rojo em computador autorizado | Árvore correta e módulos acessíveis, sem publicar |
| P02-20 | Play/Stop repetidamente | Sem objetos/forças acumulados entre sessões |

## Gate
- P01 validado separadamente.
- Pelo menos dois pares aprovados em física real e regressões críticas aprovadas.
- Sem erros bloqueadores e sem falhas de segurança conhecidas não tratadas.
- Aprovação humana antes de qualquer merge.
