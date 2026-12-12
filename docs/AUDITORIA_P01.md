# Auditoria P01 — 12/12/2026

Escopo: sete arquivos originais da main, GDD v1.0 e critérios de QA. Revisão estática manual; sem compilação Luau, Rojo build, Studio, emulador ou testes de rede. Não houve publicação, instalação, Codex ou despesa.

## Alterações
- Prototype: cooldown de extração/ativação preservado no reset; limite de solicitações de 250 ms; validação de distância e proprietário mantida; mensagens quando callback distante chega ao servidor; ownership explícito no servidor; grupos de colisão de cubos/avatares; oito estações lado a lado; monitor de recuperação 10 Hz e teto de velocidade; antigravidade com compensação integral e impulso inicial; massa recalculada após alterar densidade na elasticidade; controles separados; limpeza na morte/saída; redistribuição de vagas.
- HUD: escala de texto e contador baseado no relógio do servidor.
- Instalador offline: snapshot dos três scripts, exige Baseplate nova e modo de edição, não publica.
- README e roteiro QA atualizados; catálogo, .gitignore e configuração Rojo preservados.

## Limites e decisões
P01 mantém uma propriedade aplicada por cubo; combinações são P02. O mapa de oito bancadas é temporário. Parâmetros e disposição são provisórios. Prompts nativos podem ocultar ou sobrepor controles dependendo da câmera; uma tentativa distante que não dispara callback não gera mensagem. Grupos de colisão não abrangem avatares em fila de espera; colisões com cenário e plataforma ainda precisam ser verificadas. A seleção não consome inventário persistente, conforme protótipo. O spawn padrão é desabilitado pelo instalador; no fluxo manual/Rojo, remover ou desabilitar o spawn padrão antes de testar. O instalador deve ser regenerado se qualquer um dos três scripts mudar. Compatibilidade mobile, segurança contra exploração de movimento do personagem, comportamento físico, qualidade de quique e FPS não foram comprovados. Não mesclar antes de validar os casos de aceite.
