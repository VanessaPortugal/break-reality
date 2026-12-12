<div align="center">

# BREAK REALITY

### Your world. Your rules.

**Um sandbox multiplayer de física, criatividade e combate para Roblox.**

`ROBLOX` · `LUAU` · `PHYSICS SANDBOX` · `PvP`

[O jogo](#o-jogo) · [Mecânicas](#mecânicas) · [Desenvolvimento](#desenvolvimento) · [Tecnologia](#tecnologia)

</div>

---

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
| Laboratório | Experimente suas invenções em um espaço dedicado. |

O PvP 1x1 opcional já foi implementado em uma branch experimental, ainda sem validação no Roblox Studio. Nesta branch, inventário e progressão em sessão, laboratório e ilhas procedurais de Sector Zero estão implementados experimentalmente; validação no Studio e persistência permanecem pendentes.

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
| P05 — Inventário e progressão | Build validado em CI; Studio pendente | [PR #5](../../pull/5) |
| P06 — Sector Zero | Implementado; 518 verificações locais sem motor; CI/Studio pendentes | [Branch P06](../../tree/dev/p06-world) |
| P07 — Interface e experiência | Planejado | — |
| P08 — Persistência de dados | Planejado | — |
| P09 — Qualidade, segurança e otimização | Planejado | — |
| P10 — Lançamento inicial | Planejado | — |

**Validação:** em 12/12/2026, a [execução nº 2 da CI](https://github.com/VanessaPortugal/break-reality/actions/runs/48981960055) concluiu com sucesso a compilação Luau nativa, análise estática das regras independentes do motor, testes nativos e de regressão com mocks, validação dos nove scripts do instalador, build Rojo e conferência do XML gerado. O artefato `BREAK_REALITY_P03.rbxlx` foi disponibilizado por um dia. A execução no Roblox Studio, física real, multiplayer e desempenho permanecem pendentes. As branches experimentais permanecem separadas da versão principal até a validação.

[Auditoria P03](../../blob/dev/p03-ragdoll/docs/AUDITORIA_P03.md) · [Roteiro de testes P03](../../blob/dev/p03-ragdoll/docs/TESTES_P03.md)

**P04:** arena opcional 1x1, melhor de três rounds, seis receitas gratuitas, impactos e pontuação por saída. Relatório registra 207 verificações cumulativas com mocks, 69 novas, e 12 scripts conferidos. [CI P04, execução nº 2](https://github.com/VanessaPortugal/break-reality/actions/runs/48984559991) aprovada em 12/12/2026: compilação, análise de tipos, testes, mapeamento, build Rojo e validação XML concluídos. Testes reais no Studio pendentes. [Auditoria P04](../../blob/dev/p04-pvp/docs/AUDITORIA_P04.md) · [Roteiro de testes P04](../../blob/dev/p04-pvp/docs/TESTES_P04.md)

**P05:** inventário individual, três propriedades e receitas, cinco desafios, XP e créditos; 134 novas verificações com mocks relatadas. [CI P05, execução nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/48987861365) aprovada: compilação, análise de tipos, testes nativos e de regressão, 16 scripts, build Rojo e XML validados. Testes no Studio pendentes. Persistência planejada para P08. [Auditoria P05](../../blob/dev/p05-inventory/docs/AUDITORIA_P05.md).

**P06:** Sector Zero baseado na ART002; 26 modelos procedurais, spawn, laboratório, treinamento e arena 40×40 preservada. Orçamento previsto de 365/800 BaseParts com reserva; 499 verificações geométricas e 19 de física mock aprovadas localmente. [Auditoria](docs/AUDITORIA_P06.md) · [Testes](docs/TESTES_P06.md) · [CI](docs/CI_P06.md). Não houve execução no Studio nem CI P06.

Acompanhe as [branches](../../branches) e as [pull requests](../../pulls) para consultar o trabalho em andamento.

## Tecnologia

- **Roblox Studio:** motor, física, interface e experiência multiplayer.
- **Luau:** implementação dos sistemas de gameplay.
- **Rojo:** sincronização opcional entre código-fonte e Studio.
- **Git e GitHub:** versionamento, revisão e integração de alterações.

A arquitetura prioriza módulos reutilizáveis, validação autoritativa no servidor e compatibilidade com diferentes dispositivos.

### Estrutura da versão principal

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
<summary><strong>Executar o protótipo cumulativo P06 (experimental)</strong></summary>

1. Abra uma Baseplate nova local, em edição. Execute [INSTALL_P06](tools/INSTALL_P06.luau) na Command Bar (21 scripts, sem publicar).
2. Execute [TEST_P06](tools/TEST_P06.luau) em edição para smoke de módulos.
3. Play R15: o mapa é gerado no início da sessão. Atravesse a ponte até o laboratório e siga a sinalização para treinamento. E/F/R: extração, aplicação, ativação e reset conforme controles existentes; I: inventário; K: qualidade gráfica.
4. Test > Server & Clients com dois clientes para duelos opcionais pelo portal do spawn. Q/G/L permanecem controles de combate.
5. Siga os [testes P06](docs/TESTES_P06.md). Progresso em sessão apenas. Não publicar ou mesclar antes dos gates.

</details>

## Visão de futuro

Novas propriedades, arenas, eventos anômalos, expedições dimensionais, veículos modificáveis, chefes cooperativos e laboratórios personalizáveis. A evolução do projeto será guiada por testes de jogabilidade, desempenho e qualidade.

---

<div align="center">

**BREAK REALITY**

*The laws of physics are just the beginning.*

Desenvolvido para Roblox · Projeto em desenvolvimento

</div>
