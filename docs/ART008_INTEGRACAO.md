# Contrato de integração ART008 (v1)

Identidade aprovada: 80% VOLT CITY + 20% APEX. Nenhum modelo definitivo ou textura foi criado nesta branch.
A expansão planejada usa X/Z de -768 a +768 studs (1536x1536). O mapa ativo continua usando WorldConfig P09A (-256..256); RegionConfig.TARGET_HALF não libera caminhar em regiões novas.

## Estrutura
- WorldConfig: posições de gameplay, proteção, limites reais, arena, spawn, bancadas. Atualização futura deve passar por testes de geometria e recuperação.
- RegionConfig: deriva regiões existentes e admite EXTRA_REGIONS; PACKAGES inicialmente vazio. Exemplo apenas ilustrativo, a região abaixo deve existir antes:
```luau
{id="exemplo_local", template="ModeloAprovado", region="REGIAO_APROVADA", x=0,y=0,z=0,yaw=0,maxParts=100}
```
Cada região adicional declara x, z, width, depth, floor. Cada pacote possui ID único, nome de template local, região, posição e rotação em graus, orçamento de partes. Não inserir IDs inventados nem pacote não aprovado.
- Importar e revisar os modelos fornecidos em cópia local do Studio. Colocar Models aprovados em ServerStorage/BR_ArtTemplates com nome idêntico ao template. O carregador clona/monta automaticamente por proximidade de qualquer jogador; não chama serviços de assets ou aceita IDs do cliente. Não publica.
- Colisores, pisos, prompts e âncoras interativas são estruturas próprias do servidor (InteractionRegistry, BR_InteractionId). Nunca são destruídos pelo descarregamento visual. Importados são ancorados, sem CanCollide/CanTouch/CanQuery. Scripts, prompts, constraints e classes fora da allowlist são recusados; tags/atributos são sanitizados. A geometria visível não substitui os colisores.
- Modelos usam Atomic. Estruturas críticas persistentes ficam pequenas. Modelos, interface e som são camadas de apresentação: preservar BR_VisualKey, BR_RecipeKey, BR_EffectPulse, BR_Duel*, BR_Inventory, áudio autorizado e ControlConfig.

## Limites iniciais, não benchmarks
StreamingMinRadius 64, StreamingTargetRadius 256; carregar a 160 studs da borda, descarregar a >240 studs após 30 s sem jogador próximo; montar até um pacote por ciclo de 1 s. Até 400 partes importadas por região e 800 partes importadas montadas globalmente, 1500 descendentes e 16 luzes por template. Luzes importadas limitadas e marcadas BR_DetailLight; qualidade baixa preserva silhueta, reduz luzes. Iluminação global P09A permanece intacta; perfil definitivo de iluminação por região depende de ART008.

## Aceite
Validar primeiro pacote autorizado em cenário isolado: pivô, escala, materiais, orçamento, carregamento e descarregamento com dois clientes em regiões distintas. Testar colisor persistente, não execução de scripts importados, iluminação e acessibilidade. Medir memória, partes, draw calls e FPS com pacote real. Não liberar expansão de limites físicos nem substituir arte até aprovação do mapa, revisão de colisores e playtest.
