# P07 — Roteiro de aceite
Antes: validar CI P07 autorizada. Baseplate nova local: colar tools/INSTALL_P07.luau na Command Bar em edição; executar tools/TEST_P07.luau (19 módulos). Play R15. Não publicar. Todos os testes Studio abaixo estão pendentes.

| ID | Teste real | Resultado esperado |
|---|---|---|
| 01 | Início de sessão com dados rápidos/lentos | Loading sem porcentagem falsa, menu aparece por readiness ou timeout explícito |
| 02 | Continuar/M/ajuda/voltar | Menu funcional, sem pausar servidor; instruções de controle corretas |
| 03 | PC e mobile 960×540 e telas menores | Área segura, textos legíveis, toque ≥44 nas ações centrais, sem cobrir chat/movimento/salto |
| 04 | HUD ao atravessar spawn/lab/treino | Região, bancada, seleção, combinação e recarga reais |
| 05 | I/botão Pesquisa e fechar | Abas scrolláveis; HUD sem sobreposição; dados ausentes não liberam equipar |
| 06 | Descobrir cada propriedade e equipar | Três símbolos e nomes, equipagem por autorização existente |
| 07 | Descobrir pares e desafios | Só registros reais, XP/créditos inalterados; progressão e feedback válidos |
| 08 | Extrair perto e longe | VFX apenas no sucesso confirmado, erro textual/âmbar quando negado |
| 09 | Aplicar e combinar | Destinos reais, duas cores, um evento de combinação |
| 10 | Ativar seis receitas em ambas as fileiras | BR_EffectPulse cresce, efeito local e nenhuma mudança de trajetória |
| 11 | Antigravidade/combinação | Órbita vinculada ao BR_Force, some após expiração/reset/streaming |
| 12 | Ativar sob latência, trocar qualidade, respawn | Sem duplicação histórica, cap 64 simultâneo, cleanup de pool e marca |
| 13 | Baixa/média/alta e reduzido | Respectivos limites; sem partículas/órbitas e fade no reduzido |
| 14 | ART004 não cadastrado | Nenhum Sound reproduzido nem tentativa de asset inexistente |
| 15 | Dois clientes no portal voluntário | Fila/saída, tela de duelo, cronômetro real, controles Q/G/L/touch/gamepad |
| 16 | Round, empate, vitória e desistência | Pontos/resultado oficial, recuperação/retorno, HUD volta após 7s |
| 17 | Arena física | Ring 40×40, acabamento sem colisão/toque/query, sem alterar knockback |
| 18 | Ragdoll e impactos | Modais fechados, controles anteriores, recuperação sem interferência |
| 19 | Segurança e isolamento | Nenhuma nova entrada remota; tentar ações inválidas não altera servidor |
| 20 | Regressão P01–P06 e perfil de desempenho | Oito bancadas, inventário, receitas, mapa, quedas, PC/mobile; medir FPS/memória e contagem real |

Offline: tests/presentation_native.luau + tests/presentation_mock.lua; testes P06 e regressões cumulativas na CI. Smoke em edição só confere módulos e plano; não substitui Play real.
