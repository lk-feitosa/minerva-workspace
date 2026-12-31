# Workspace Orquestrado pela Minerva

Leia e siga integralmente as regras locais em:
* [`.agents/AGENTS.md`](.agents/AGENTS.md) — fluxo Git, branches semânticas, commits com emoji e disciplina `ponytail`.
* [`.agents/MINERVA.md`](.agents/MINERVA.md) — manifesto da Minerva (leis invioláveis), Painel/Kanban opcionais via `/minerva --full` e alocação consultiva de modelos.
* [`.agents/roles/`](.agents/roles/) — guias de especialidade sob demanda (`front-end.md`, `back-end.md`, `devops.md`, `data.md`, `mobile.md`, `security.md`, `test-qa.md`, `docs.md`, `review.md`).

## Estado Vivo do Projeto
* **Especificação & Arquitetura:** `docs/spec.md`, `docs/architecture.md`, `docs/adr/`
* **Quadro Kanban:** `.kanban/board.json` *(UI web em `http://localhost:3334` apenas com `/minerva --full`)*
* **Painel de Telemetria:** `http://localhost:3333` *(opcional, somente com `/minerva --full`)*
* **Modo & Host:** `.agents/runtime.json` (`mode: "governance"` padrão enxuto; `mode: "full"` com Painel/Kanban/Cotas)
* **Economia de Contexto:** execute logs/buscas pesadas via `context-mode` MCP (`.mcp.json`) quando disponível; use `ponytail` e `ai-memory`.
* **Nova conversa:** leia `.agents/MINERVA.md`, `docs/spec.md` e `.kanban/board.json` — o estado vive em disco.
