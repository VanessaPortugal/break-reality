# BREAK REALITY — Stage 04B.3 QA1 — 16/12/2026
Base oficial 9c6a5b9; GEM-001 ignorado. Não é homologação nem publicação.

## Instalação
- Pacote inclui cópia XML preparada a partir da recuperação R03 Stage02, atualizada via Stage031 e B3. Original preservado. A montagem BR_PREPARAR_R03 ainda é necessária conforme fluxo oficial, pois o XML original é PREPARATION_ONLY.
- Para atualizar uma cópia XML Stage031/B1/B2 exata: Linux Mint/Vinegar: `bash ATUALIZAR_BR04B3.sh entrada.rbxlx saida.rbxlx`. Windows: `ATUALIZAR_BR04B3.cmd entrada.rbxlx saida.rbxlx`. Python 3. Não usa rede, não sobrescreve arquivos. Executar a partir da estrutura de diretórios do pacote.
- Por padrão B3 está desligado. Somente no Studio, após montagem oficial e antes do Play, atributo booleano Workspace BR_Stage04B3QA=true habilita B2+B3. Atributo ausente/falso mantém rotina anterior; B2 isolado continua disponível.
- O XML contém o registro local verificado, que não deve ser copiado ao GitHub. Não editar manualmente hashes ou substituir assets.

## Construção
4 setores comerciais, 4 residenciais e 2 APEX (80/20 por contagem); 30 torres procedurais de skyline, duas lojas com interiores oficiais, 8 árvores e 6 postes aprovados. 12 faixas terrestres, dois canais e margens, duas pontes com guarda-corpos/pilares construídos sobre decks anteriores, costa em degraus e superfícies visuais de mar.
Os novos volumes são candidatos procedurais, não arte definitiva. Água visual sem natação. A área existente e os 18 templates BR008 são preservados; integração integral dos lotes 001–009 não demonstrada. O terreno visual Alpha02 pode ocultar a costa; não foi modificado. Sem alteração de missões, inventário, PvP, cristais e progressão.
Modelos Atomic, partes ancoradas, decoração sem colisão/consulta/toque, sem luzes dinâmicas adicionais, teto de 800 BaseParts B3; LOD real, triângulos/FPS e streaming no dispositivo ainda não medidos. B2+original já têm custo significativo. Não declarar homologação visual ou física.

## Evidência
18 regressões Lua 5.4 executadas, 128 verificações do plano, 3 scripts Python de geometria/contrato aprovados. Instalador gerou XML de 67 fontes com original intacto; teste de execução do Studio não realizado. Compilador Luau não instalado e download GitHub indisponível; parsing Lua 5.4 dos novos módulos não equivale à compilação Luau. CI oficial .yml.disabled com condição de confirmação de orçamento e variável BR_CI_APPROVED; não ativada sem comprovação de franquia e bloqueio financeiro. Nenhuma despesa adicional.
