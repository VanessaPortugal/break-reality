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

O PvP 1x1 opcional já foi implementado em uma branch experimental, ainda sem validação no Roblox Studio. A progressão por descobertas e o mapa procedural também foram implementados experimentalmente; a exploração ampliada e a persistência permanecem planejadas.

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

**Fase atual:** Alpha 01 em validação técnica. O jogo ainda não foi publicado.

| Marco | Status | Acompanhamento |
| :--- | :--- | :--- |
| P00 — Estrutura e arquitetura | Base criada | [Código principal](../../tree/main) |
| P01 — Transferência de propriedades | Código revisado; testes reais pendentes | [PR #1](../../pull/1) |
| P02 — Combinações de propriedades | Código experimental; testes reais pendentes | [PR #2](../../pull/2) |
| P03 — Física e ragdoll | Build validado em CI; testes no Studio pendentes | [PR #3](../../pull/3) |
| P04 — Combate PvP | Build validado em CI; Studio pendente | [PR #4](../../pull/4) |
| P05 — Inventário e progressão | Build validado em CI; Studio pendente | [PR #5](../../pull/5) |
| P06 — Mapa e laboratório | Build validado em CI; Studio pendente | [PR #6](../../pull/6) |
| P07 — Interface e experiência | Build validado em CI; Studio pendente | [PR #7](../../pull/7) |
| P08 — Persistência de dados | Build validado em CI; Studio pendente | [PR #8](../../pull/8) |
| P09 — Qualidade, segurança e otimização | P09 CORE compilada; multiplayer e acabamento pendentes | [PR #11](../../pull/11) |
| P10 — Lançamento inicial | Alpha 01 compilada; playtest visual reprovado; integração pendente | [PR #12](../../pull/12) |

**Validação:** em 12/12/2026, a [execução nº 2 da CI](https://github.com/VanessaPortugal/break-reality/actions/runs/48981960055) concluiu com sucesso a compilação Luau nativa, análise estática das regras independentes do motor, testes nativos e de regressão com mocks, validação dos nove scripts do instalador, build Rojo e conferência do XML gerado. O artefato `BREAK_REALITY_P03.rbxlx` foi disponibilizado por um dia. A execução no Roblox Studio, física real, multiplayer e desempenho permanecem pendentes. As branches experimentais permanecem separadas da versão principal até a validação.

[Auditoria P03](../../blob/dev/p03-ragdoll/docs/AUDITORIA_P03.md) · [Roteiro de testes P03](../../blob/dev/p03-ragdoll/docs/TESTES_P03.md)

**P04:** arena opcional 1x1, melhor de três rounds, seis receitas gratuitas, impactos e pontuação por saída. Relatório registra 207 verificações cumulativas com mocks, 69 novas, e 12 scripts conferidos. [CI P04, execução nº 2](https://github.com/VanessaPortugal/break-reality/actions/runs/48984559991) aprovada em 12/12/2026: compilação, análise de tipos, testes, mapeamento, build Rojo e validação XML concluídos. Testes reais no Studio pendentes. [Auditoria P04](../../blob/dev/p04-pvp/docs/AUDITORIA_P04.md) · [Roteiro de testes P04](../../blob/dev/p04-pvp/docs/TESTES_P04.md)

**P05:** inventário individual, três propriedades e receitas, cinco desafios, XP e créditos; 134 novas verificações com mocks relatadas. [CI P05, execução nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/48987861365) aprovada: compilação, análise de tipos, testes nativos e de regressão, 16 scripts, build Rojo e XML validados. Testes no Studio pendentes. Persistência planejada para P08. [Auditoria P05](../../blob/dev/p05-inventory/docs/AUDITORIA_P05.md).

**P06:** Sector Zero procedural baseado no ART002, com spawn, laboratório, treinamento e arena isolada; demais regiões reservadas. 21 scripts, 518 verificações simuladas relatadas. [CI P06, execução nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/48992331442) aprovada: compilação, análise estática, testes nativos e regressões, 21 scripts, build Rojo e XML validados. Testes no Studio pendentes. [Auditoria P06](../../blob/dev/p06-world/docs/AUDITORIA_P06.md).

**P07:** interface responsiva e VFX procedurais baseados no ART003, menu, inventário, HUD, PvP, qualidade gráfica e movimento reduzido. 25 scripts conferidos e 2.030 verificações simuladas relatadas. Áudio preparado, sem assets sonoros ativos. [CI P07, execução nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/48995398539) aprovada: compilação, análise estática, testes nativos e regressões, 25 scripts, build Rojo e XML validados. Testes no Studio pendentes. [Auditoria P07](../../blob/dev/p07-presentation/docs/AUDITORIA_P07.md).

**P08:** persistência autoritativa, migração versionada, controle de concorrência, autosave e preferências cosméticas. 29 scripts e 88 verificações simuladas relatadas. DataStore real desativado; Studio usa armazenamento isolado em memória. [CI P08, execução nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/49000008060) aprovada: compilação, análise estática, testes nativos e regressões, 29 scripts, build Rojo e XML validados. DataStore real desativado; testes no Studio pendentes. [Auditoria P08](../../blob/dev/p08-persistence/docs/AUDITORIA_P08.md).

**P09A:** primeiro playtest P08 revelou dificuldades de interação, conflito I/O e necessidade de acabamento. P09A corrige controles, sinalização, prompts e tutorial, com 32 scripts e 43 verificações simuladas relatadas. [CI P09A, execução nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/49007095272) aprovada; compilação, análise estática, regressões e build Rojo/XML validados. Segundo playtest no Studio: tutorial, extração, aplicação, ativação, combinação e progressão aprovados conforme relato; zoom I/O e avisos do Studio ainda em investigação. Acabamento visual e QA multiplayer/mobile pendentes. [PR #9](../../pull/9) contém uma revisão ampla independente, ainda não integrada nem aprovada. [Checklist P09A](../../blob/dev/p09a-gameplay/docs/TESTES_P09A.md).

**P09 CORE:** revisão independente de apresentação, derivada da P09A validada. Fila PvP, preparação de streaming, retorno, distribuição de oito bancadas e validações de servidor; 39 scripts e 199 verificações simuladas relatadas. Carregador artístico preparado, desativado sem pacotes aprovados; mapa ativo permanece o da P09A. [CI P09 CORE, execução nº 1](https://github.com/VanessaPortugal/break-reality/actions/runs/49016863143) aprovada: compilação, análise estática, testes nativos, regressões, 39 scripts e build Rojo/XML validados. [Checklist](../../blob/dev/p09-core-hardening/docs/TESTES_P09_CORE.md). Multiplayer e desempenho ainda exigem teste no motor.

**P10 ALPHA 01:** 43 scripts, HUD R5 e aproximações visuais nativas em nove posicionamentos; 33 verificações locais de acesso e perfis relatadas. [CI Alpha 01](https://github.com/VanessaPortugal/break-reality/actions/runs/49111416994) aprovada em 13/12/2026: compilação, análise estática, regressões, 43 fontes e RBXLX. Playtest visual da mesma build no Studio mostrou plataformas antigas, decoração nativa simplificada, sobreposição do perfil com controles Roblox e menu sem identidade final. Integração visual reprovada pela direção; não liberar teste hospedado desta revisão. Modelos originais e expansão navegável pendentes. Teste hospedado restrito a contas autorizadas, perfis temporários em memória. [CI manual](../../actions/workflows/p10-alpha01-ci.yml) disponível. Multiplayer permanece pendente. [Documentação](../../blob/dev/p10-alpha01/docs/P10_ALPHA01.md).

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
<summary><strong>Executar o protótipo inicial</strong></summary>

1. Abra uma Baseplate nova no Roblox Studio.
2. Em `ReplicatedStorage`, crie uma pasta `BreakReality` e um ModuleScript `Properties` com o conteúdo de [Properties.luau](src/shared/Properties.luau).
3. Em `ServerScriptService`, crie um Script `Prototype` com [Prototype.server.luau](src/server/Prototype.server.luau).
4. Em `StarterPlayer > StarterPlayerScripts`, crie um LocalScript `HUD` com [HUD.client.luau](src/client/HUD.client.luau).
5. Execute Play e siga os controles do protótipo: E para extrair/aplicar, F para ativar e R para reiniciar.
6. Observe o Output e siga o [roteiro de testes](docs/TESTES.md).

Alternativamente, utilize o mapeamento [Rojo](default.project.json). Para versões experimentais, consulte o README e as ferramentas da branch correspondente.

</details>

## Visão de futuro

Novas propriedades, arenas, eventos anômalos, expedições dimensionais, veículos modificáveis, chefes cooperativos e laboratórios personalizáveis. A evolução do projeto será guiada por testes de jogabilidade, desempenho e qualidade.

---

<div align="center">

**BREAK REALITY**

*The laws of physics are just the beginning.*

Desenvolvido para Roblox · Projeto em desenvolvimento

</div>
