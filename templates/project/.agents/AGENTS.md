# AGENTS.md — Regras Gerais do Projeto

Este repositório é orquestrado pela **Minerva** (`~/.minerva` / `.agents/MINERVA.md`).

## 1. Fluxo Git & Branches Semânticas (Controle de Alteração)
* **`main` é estável:** só recebe promoção de `test` com aprovação explícita do usuário (`minerva_bootstrap.py . --promote-test`).
* **`test` é homologação/integração:** recebe merges `--no-ff` das demandas após QA + build/typecheck + Reviewer (`minerva_bootstrap.py . --merge-to-test "<branch>"`).
* **Proibido** criar branches genéricas (`sprint-1`, `sprint-2`, `teste`) ou commitar/mergear direto em `main`.
* Crie sempre branches semânticas ligadas à demanda **a partir de `test`**: `feature/<slug-semantico>`, `fix/<slug>`, `refactor/<slug>`, `docs/<slug>` (`minerva_bootstrap.py . --start-feature "<slug>"` inicializa o git se necessário e commita a governança pendente na `test`).
* Sub-branches opcionais para trabalho paralelo do time: `agent/ui`, `agent/backend`, `agent/devops`, `agent/data`, `agent/mobile`, `agent/security`, `agent/tests`, `agent/docs`, `agent/review`.
* **Continuidade:** ajustes da mesma demanda permanecem na mesma branch ativa. Nunca force-push em `main`/`test`.

## 2. Convenção de Commits com Emojis
* `✨ feat(<escopo>):` nova funcionalidade
* `🐛 fix(<escopo>):` correção de bug
* `🎨 style/ui(<escopo>):` layout, CSS, design system
* `♻️ refactor(<escopo>):` melhoria interna sem alterar comportamento
* `🧪 test(<escopo>):` testes unitários, integração ou E2E
* `📄 docs(<escopo>):` documentação (`docs/`, ADR, README)
* `🔧 chore(<escopo>):` configuração, dependências, CI/tooling

## 3. Disciplina de Código & Economia de Contexto
* **`ponytail`:** faça a menor alteração limpa que resolve o problema, sem duplicar helpers ou criar abstrações especulativas.
* **`context-mode`:** use `ctx_execute` / `ctx_search` para logs e inspeções pesadas sem poluir a janela de contexto.
* **`ai-memory`:** consulte decisões anteriores no `ai-memory` e registre novas decisões relevantes em `docs/adr/` e no MCP.
* **Kanban:** mantenha `.kanban/board.json` sincronizado ao iniciar, mover ou concluir tarefas (o Painel/Kanban web é opcional e só sobe com `/minerva --full`).
* **Nova conversa / contexto limpo:** leia `.agents/MINERVA.md`, `docs/spec.md` e `.kanban/board.json` antes de começar — a governança vive em disco e não precisa ser recriada.
