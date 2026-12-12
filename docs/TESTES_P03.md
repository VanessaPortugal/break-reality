# P03 — testes reais pendentes
Todas as linhas abaixo: NÃO EXECUTADO no Roblox Studio. Antes de aprovar, executar também docs/TESTES.md e docs/TESTES_P02.md nas respectivas versões isoladas e na cumulativa. Registrar commit, dispositivo, logs, resultado e reprodução.

| ID | Teste | Aceite |
|---|---|---|
| P03-01 | Instalar P03 em Baseplate nova; salvar/reabrir | 9 scripts nas 3 pastas, sem erro ou publicação |
| P03-02 | Executar tools/TEST_P03.luau em edição | BR_P03_ENGINE_SMOKE_OK, 7 módulos, 6 receitas |
| P03-03 | Play R15 legado Motor6D; ativar cada pad | 14 juntas temporariamente soltas, raiz preservada, sem morte |
| P03-04 | Repetir com AvatarJointUpgrade/AnimationConstraint | Sockets reutilizados ou criados; restauração completa |
| P03-05 | R6, rig incompleto ou personagem sentado | Recusa, nenhuma alteração permanente |
| P03-06 | Elasticidade e Ricochete | Reação elástica; no máximo um rebote adicional condicionado ao chão |
| P03-07 | Antigravidade e Salto flutuante | Elevação limitada; sem força sustentada em avatar |
| P03-08 | Propulsão e Voo curto | Deslocamento direcional limitado |
| P03-09 | Pad Receita da bancada sem receita e com cada uma das seis | Recusa quando vazia; perfil correto quando aplicada |
| P03-10 | Atravessar ContactBumper | Contato validado pelo servidor; uma ativação |
| P03-11 | Spam de prompt/toque/contato, inclusive durante ragdoll | Intervalo, proteção e capacidade respeitados |
| P03-12 | Spawn, bancadas, faixa verde de recuperação | Sem impacto; nenhuma colisão de cubo com avatar |
| P03-13 | Sair da zona durante efeito ou cair do piso | Recuperação na faixa verde, controle restaurado |
| P03-14 | Aguardar duração normal | Ragdoll termina em 1,6–2 s + passo do monitor; proteção pós-impacto |
| P03-15 | Morrer, resetar avatar, reentrar durante efeito | Juntas/constraints limpas; sem estado preso |
| P03-16 | Sair do servidor durante efeito; dois clientes simultâneos | Vaga e conexões liberadas; sem efeito em terceiros |
| P03-17 | Verificar assemblies, ownership, colisões e velocidade | Servidor controla durante efeito; retorno automático; limites amostrados |
| P03-18 | Personagens com acessórios/escalas variados | Sem perda de controle ou colisões indevidas; rigs incompatíveis recusados |
| P03-19 | Mobile e gamepad; HUD e prompts | Toque acessível, texto legível, câmera estável |
| P03-20 | 2–8 clientes, ciclos repetidos, monitor de FPS e memória | Meta 30 FPS em dispositivo modesto; sem acúmulo de objetos |
| P03-21 | Verificar abusos, latência e movimento forjado | Sem alvo arbitrário, sem impacto fora da área; relatar riscos |
| P03-22 | Build Rojo em CI aprovado, abrir rbxlx e Play | Árvore e código conferidos, jogo executa localmente |
| P03-23 | Comparar P01/P02/P03 | Extração, transferência, cooldown, seis receitas e reset preservados |

Gate: P01 e P02 testados; recuperação de R15 estável, nenhum bloqueador; sem merge/publicação sem aprovação. Se ragdoll não for estável, mantê-lo desativado no MVP. Sem PvP nesta fase.
