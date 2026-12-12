# P09A — Novo playtest real
Todos os casos de Studio são PENDENTES. Use Baseplate local nova, INSTALL_P09A na Command Bar em edição, TEST_P09A em edição (smoke de 24 módulos), depois Play R15. Não publicar nem ativar API Services. Studio usa memória isolada da P08. Começar pelo teste de interação antes de avaliar arte.

| ID | Procedimento | Aceite |
|---|---|---|
| 01 | Play e F9 | Sem erro; diagnóstico INPUT AUDIT; registrar Action Bindings CAS/IAS e PlayerModule/CameraModule |
| 02 | I/O e scroll | Zoom normal, inventário não abre |
| 03 | B e Pesquisa | Abre/fecha inventário; botão permanece disponível em exploração |
| 04 | WASD, setas, espaço, mouse, Shift, Esc, chat, Tab, mochila | Comportamento padrão preservado; digitar B/M/K no chat não aciona UI |
| 05 | Siga guia desde spawn | Ponte e núcleo de Elasticidade reconhecíveis; objetivo visível |
| 06 | Extrair com E | Nome e feedback; passo só avança após sucesso |
| 07 | Ir à bancada indicada | Número e nome corretos; prompts de outras bancadas ausentes |
| 08 | Aplicar e ativar | E/F distintos, sucesso, recarga, cubo demonstra efeito |
| 09 | Extrair fonte distinta e aplicar | Duas propriedades, receita correta, passo 4 |
| 10 | Ativar combinação | Passo 5, feedback e receitas no inventário |
| 11 | Reset em cada etapa, respawn, falha, repetir | Guia não fica preso; sem recompensa duplicada |
| 12 | Guia e menu | Ocultar/reabrir; modais não deixam prompts dispararem por engano |
| 13 | Dois clientes e oito bancadas | Cada um só vê controles próprios; ações cruzadas recusadas |
| 14 | Tentar ativar longe, em alvo desabilitado ou morto | Servidor rejeita sem progresso |
| 15 | Terminal, treinamento, portal | Prompts e sinais reconhecíveis, novos alcances, mecânica intacta |
| 16 | Device Emulator celular 960×540 e menor | Touch prompts, botões, safe area; sem cobrir analógico, salto e chat |
| 17 | Controller Emulator | X/quadrado extrai/aplica/reset contextual, Y/triângulo ativa; Select navega, R2 seleciona, B cancela nativamente |
| 18 | Arena 2 clientes | X ataque, Y troca poder, botão sair; Q/G/L PC; kit e rounds originais |
| 19 | Combate/ragdoll, recuperação | Guia e modais ocultos; física original, sem novas vantagens |
| 20 | Regressão P01–P08 | Receitas, XP, persistência mock, VFX, qualidade, toque e PC |
| 21 | Rejoin perfil sintético no mesmo servidor | Guia oculto se combinação já concluída; botão Guia reabre |
| 22 | Registrar imagens e problemas | Captura em PC e mobile, relatório de cada falha, latência e FPS medidos |

Gate: primeira extração/aplicação/ativação/combinação sem instrução externa, sem conflito de I/O, sem erro de cliente/servidor e sem bloqueio dos controles nativos. Não aprovar por compilação apenas.
