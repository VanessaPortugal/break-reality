# P06 — Sector Zero | Auditoria técnica

Data: 12/12/2026. Base: `14232e4b0e96f04182587aa73f02dedbf3c6d397`. A [CI P05 nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/48987861365) foi aprovada; não certifica P06.

## Fontes e decisões
- [ART002](https://drive.google.com/file/d/1MxCKZJEgnJE22VR_KpG0l1YiR_Dj8czd/view) e [especificações técnicas](https://drive.google.com/drive/folders/1JM0MikfNCSyNIWUt8ZPNunK1CpxUK-Pm): manifesto, catálogo, LEIA_ME, planta cotada e sete pranchas. Dimensões e limites técnicos prevalecem.
- WorldConfig preserva nove regiões cotadas e seis pontes originais. P06 abre Spawn, Lab, Training e a arena funcional isolada por portal; outras ilhas não são geradas. A ponte adicional TRAIN_ACCESS liga Lab a Training sem abrir a zona PvP reservada. Mezanino navegável e acabamento PvP ficam fora desta etapa.
- Bancadas: duas fileiras de quatro, direção Z espelhada, limite frontal de 48 studs mantido; largura lateral de 9,5 e recuo de 5 studs são adaptações ao laboratório compacto. As cápsulas e amostras de treinamento foram deslocadas para liberar as pistas. Testar trajetória e recuperação no motor real.
- Núcleo suspenso: pivô (0,38,0), centro em Y48, coroa em Y58. Paleta ART002 aplicada; somente RGB das propriedades alterado, sem alterar valores físicos.

## Arquitetura
WorldConfig (dados), ArchitectureKit (26 modelos originais por ID, dimensões nominais e teto de peças), WorldPlan (descritores determinísticos), WorldBuilder (instanciação, iluminação, grupos de colisão, recuperação) e Graphics (modo baixo padrão/normal por K e toque). Não são meshes importados. As dimensões nominais são registradas em BR_NominalSize; a conferência de envelopes e aparência finais no Studio continua necessária.

Estruturas físicas são explícitas: pisos e guarda-corpos. Decoração fica ancorada, sem CanCollide, CanTouch ou CanQuery. Os grupos BR_Cubes, BR_Ragdoll e BR_Duel não colidem com guarda-corpos. Prompts, colisores originais, sensores e validações permanecem nos serviços de gameplay. BR_VisualKey, BR_RecipeKey e BR_EffectPulse preservados. ArenaRules, ImpactRules, ProgressionRules e inventário lógico preservados; coordenadas adaptadas aos referenciais originais. A arena tem 40×40 studs e as regras competitivas não foram alteradas. A recuperação geral exclui duelos/impactos ativos e retorna jogadores fora dos limites ou abaixo de Y=-24 ao spawn, sem limpar inventário. Não equivale a garantia de ausência de falhas no motor.

## Orçamento geométrico previsto
292 BaseParts do plano (25 estruturais e 267 visuais), +3 âncoras de luz = 295. Reserva de gameplay: 70. Total planejado conservador: 365/800. O builder verifica a contagem e o teto. Contagem de instâncias reais da sessão e FPS pendentes. Modo baixo oculta detalhes decorativos e luzes locais; não reduz quantidade de instâncias do servidor.

## Evidência
- 499 assertions do plano/configuração e 19 do ciclo físico simulado passaram em Lua 5.4, com adaptação de sintaxe no mock, sem motor Roblox. Arquivos locais relevantes conferidos por Git blob hash com o repositório. 9 zonas, 6 pontes originais e limites dos 26 IDs comparados com os dados ART002.
- A suite Luau nova usa parâmetros tipados, coleções homogêneas e fronteiras explicitamente any/nonstrict para evitar inferência de tipos incompatíveis. Não foi possível executar luau-compile, luau-analyze ou Rojo localmente (binários indisponíveis e download sem acesso). As suites cumulativas e mock de inventário adaptado estão na CI preparada; não declarar reexecução destas nesta etapa.
- Não houve execução no Studio, medição de FPS, build RBXLX P06 ou publicação. Gate: CI P06, seguida de testes reais em R15, dois clientes e dispositivos modestos.
