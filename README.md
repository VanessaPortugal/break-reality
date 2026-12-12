<div align="center">

# BREAK REALITY

### Your world. Your rules.

**Um sandbox multiplayer de física, criatividade e combate para Roblox.**

`ROBLOX` · `LUAU` · `PHYSICS SANDBOX` · `PvP`

[O jogo](#o-jogo) · [Mecânicas](#mecânicas) · [Desenvolvimento](#desenvolvimento) · [Tecnologia](#tecnologia)

</div>

---

## P09 CORE — Continuidade em paralelo ao ART008

**Estado desta branch:** revisão independente da P09A validada (`76b1e0654b166db0da9829a2b31663228dadedfc`). O segundo playtest da P09A confirmou tutorial, inventário, extração, aplicação, ativação, combinação e progressão, conforme relato da equipe. P09 CORE: 199 verificações offline novas aprovadas; Studio, CI nativo e Rojo pendentes. Esta nota prevalece sobre o histórico de marcos abaixo.

- [Instalador cumulativo — 39 scripts](tools/INSTALL_P09_CORE.luau)
- [Smoke de Studio — 31 módulos](tools/TEST_P09_CORE.luau)
- [Auditoria técnica](docs/AUDITORIA_P09_CORE.md)
- [Checklist do Pietro](docs/TESTES_P09_CORE.md)
- [Integração ART008](docs/ART008_INTEGRACAO.md)
- [CI desativada](docs/CI_P09_CORE.md)

Revisão técnica: `49cafc6c3074034aa9e284e3947f9663fb33d6ef`. Estética do mapa ativo preservada; envelope 1536 × 1536 reservado à integração futura. Sem publicação, merge, DataStore de produção ou gastos adicionais.

## O jogo

E se as leis da física pudessem ser coletadas, combinadas e reescritas?

Em **BREAK REALITY**, objetos comuns se transformam em invenções extraordinárias. Extraia propriedades do ambiente, transfira-as para outros objetos e descubra novas formas de explorar, criar e competir.

A proposta combina experimentação livre, progressão por descoberta e combate baseado em física. Cada combinação abre espaço para estratégias diferentes.

> **Descubra. Extraia. Combine. Quebre a realidade.**

## Mecânicas

| Sistema | Experiência |
| :--- | :--- |
| Transferência de propriedades | Extraia características físicas do ambiente e aplique-as a outros objetos. |
| Combinações | Crie novos efeitos ao combinar propriedades distintas. |
| Física e ragdoll | Experimente impactos, impulsos e reações físicas dinâmicas. |
| PvP | Enfrente outros jogadores em arenas opcionais, utilizando criatividade e habilidade. |
| Exploração | Descubra propriedades, desafios e novas possibilidades de interação. |
| Inventário e progressão | Registre descobertas, equipe propriedades e conquiste XP/créditos de pesquisa sem vantagens competitivas. |
| Laboratório | Experimente suas invenções em um espaço dedicado. |

O PvP 1x1 opcional já foi implementado em uma branch experimental, ainda sem validação no Roblox Studio. Nesta branch, inventário, cinco desafios introdutórios e progressão em sessão estão implementados experimentalmente; mapa ampliado e persistência permanecem planejados.

### Propriedades iniciais

| Propriedade | Efeito | Situação |
| :--- | :--- | :--- |
| Elasticidade | Quiques e ricochetes | Em protótipo |
| Antigravidade | Elevação e flutuação | Em protótipo |
| Propulsão | Impulsos direcionais | Em protótipo |
| Magnetismo | Atração e repulsão | Planejado |
| Congelamento | Alteração de superfícies | Planejado |
| Repulsão | Ondas de impacto | Planejado |

As primeiras receitas experimentais são **Salto flutuante**, **Ricochete** e **Voo curto**.

## Desenvolvimento

**Fase atual:** prototipagem técnica (pré-alpha). O jogo ainda não foi publicado.

| Marco | Status | Acompanhamento |
| :--- | :--- | :--- |
| P00 — Estrutura e arquitetura | Base criada | [Código principal](../../tree/main) |
| P01 — Transferência de propriedades | Código revisado; testes reais pendentes | [PR #1](../../pull/1) |
| P02 — Combinações de propriedades | Código experimental; testes reais pendentes | [PR #2](../../pull/2) |
| P03 — Física e ragdoll | Build validado em CI; testes no Studio pendentes | [PR #3](../../pull/3) |
| P04 — Combate PvP | Build validado em CI; Studio pendente | [PR #4](../../pull/4) |
| P05 — Inventário e progressão | Experimental; 134 verificações novas aprovadas com simulações; CI/Studio pendentes | [Branch P05](../../tree/dev/p05-inventory) |
| P06 — Mapa e laboratório | Planejado | — |
| P07 — Interface e experiência | Planejado | — |
| P08 — Persistência de dados | Planejado | — |
| P09 — Qualidade, segurança e otimização | Planejado | — |
| P10 — Lançamento inicial | Planejado | — |

**Validação:** em 12/12/2026, a [execução nº 2 da CI](https://github.com/VanessaPortugal/break-reality/actions/runs/48981960055) concluiu com sucesso a compilação Luau nativa, análise estática das regras independentes do motor, testes nativos e de regressão com mocks, validação dos nove scripts do instalador, build Rojo e conferência do XML gerado. O artefato `BREAK_REALITY_P03.rbxlx` foi disponibilizado por um dia. A execução no Roblox Studio, física real, multiplayer e desempenho permanecem pendentes. As branches experimentais permanecem separadas da versão principal até a validação.

[Auditoria P03](../../blob/dev/p03-ragdoll/docs/AUDITORIA_P03.md) · [Roteiro de testes P03](../../blob/dev/p03-ragdoll/docs/TESTES_P03.md)

**P04:** arena opcional 1x1, melhor de três rounds, seis receitas gratuitas, impactos e pontuação por saída. Relatório registra 207 verificações cumulativas com mocks, 69 novas, e 12 scripts conferidos. [CI P04, execução nº 2](https://github.com/VanessaPortugal/break-reality/actions/runs/48984559991) aprovada em 12/12/2026: compilação, análise de tipos, testes, mapeamento, build Rojo e validação XML concluídos. Testes reais no Studio pendentes. [Auditoria P04](../../blob/dev/p04-pvp/docs/AUDITORIA_P04.md) · [Roteiro de testes P04](../../blob/dev/p04-pvp/docs/TESTES_P04.md)

**P05:** inventário individual, 3 propriedades descobríveis, 3 receitas registráveis, 5 desafios, nível e créditos de pesquisa. 134 novas verificações executadas em Lua 5.4 com mocks; nenhum build ou Studio P05 executado. [Auditoria P05](docs/AUDITORIA_P05.md) · [Roteiro P05](docs/TESTES_P05.md) · [CI P05](docs/CI_P05.md)

Acompanhe as [branches](../../branches) e as [pull requests](../../pulls) para consultar o trabalho em andamento.

## Tecnologia

- **Roblox Studio:** motor, física, interface e experiência multiplayer.
- **Luau:** implementação dos sistemas de gameplay.
- **Rojo:** sincronização opcional entre código-fonte e Studio.
- **Git e GitHub:** versionamento, revisão e integração de alterações.

A arquitetura prioriza módulos reutilizáveis, validação autoritativa no servidor e compatibilidade com diferentes dispositivos.

### Estrutura do projeto

```text
break-reality/
├── docs/                     # Documentação e testes
├── src/
│   ├── client/               # Interface e controles
│   ├── server/               # Gameplay e regras do servidor
│   └── shared/               # Catálogo e módulos compartilhados
├── default.project.json      # Mapeamento Rojo
└── README.md
```

As branches de desenvolvimento podem conter módulos, ferramentas e testes adicionais.

<details>
<summary><strong>Executar protótipo P09A (experimental)</strong></summary>

Use os arquivos e roteiro P09A abaixo. B: inventário; I/O: câmera nativa; M: menu; K: qualidade; E/F/R: laboratório. Q/G/L: PvP PC. Gamepad X/Y e navegação nativa; toque pelos prompts e botões. Não habilitar API Services.

</details>

## Visão de futuro

Novas propriedades, arenas, eventos anômalos, expedições dimensionais, veículos modificáveis, chefes cooperativos e laboratórios personalizáveis. A evolução do projeto será guiada por testes de jogabilidade, desempenho e qualidade.

---

<div align="center">

**BREAK REALITY**

*The laws of physics are just the beginning.*

Desenvolvido para Roblox · Projeto em desenvolvimento

</div>


## P09A — Jogabilidade e compatibilidade (experimental)

Base P08 validada na [CI nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/49000008060). Esta branch é independente da P09 geral. Inventário B, zoom I/O nativo, identificação de bancadas, prompts contextualizados, tutorial de cinco marcos e navegação com safe insets. 43 verificações offline em Lua 5.4; 32 scripts conferidos. CI e Studio P09A pendentes.

- [Instalador cumulativo P09A](tools/INSTALL_P09A.luau)
- [Smoke de módulos](tools/TEST_P09A.luau)
- [Auditoria](docs/AUDITORIA_P09A.md) · [Roteiro de playtest](docs/TESTES_P09A.md) · [CI](docs/CI_P09A.md)

Baseplate nova local, Command Bar em edição: execute INSTALL_P09A e TEST_P09A, depois Play R15. DataStore real permanece desativado. Não publique, mescle ou habilite APIs. A P09A não aprova acabamento visual, anti-cheat geral ou desempenho.
