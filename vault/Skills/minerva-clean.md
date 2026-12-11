---
tags:
  - ai/skill
  - category/orchestration
  - authorial/minerva
name: "minerva-clean"
updated_at: "2026-12-10T22:00:00Z"
---

# `minerva-clean` (`/minerva-clean` / `/minervaend`)

> [!INFO] **Metadados**
> - **Origem:** Autoral (`lk-feitosa/minerva-workspace`)
> - **Comando:** `/minerva-clean` *(ou `/minervaend`)*
> - **CLI direta:** `python ~/.minerva/toolkits/minerva_bootstrap.py . --clean` *(adicione `--purge-docs` para remover também `docs/`)*
> - **Categoria:** [[Skills/🤖 Orquestração, Agentes & Maestri|🤖 Orquestração, Agentes & Maestri]]

---

## O que faz

Remove de forma cirúrgica os artefatos instalados pela Minerva em um projeto, sem apagar seu código-fonte ou configurações personalizadas:

1. **Encerra processos ligados ao projeto:** para instâncias do `painel.py` (`:3333`) e `kanban.py` (`:3334`) cujo `--projeto` aponte para o repositório atual.
2. **Remove pastas e marcações exclusivas:** `.agents/`, `.kanban/`, `.maestri/ports.json`, `.maestri/activity.json` e `AGENTS.md` da raiz (se gerado pela Minerva).
3. **Limpa configs mescladas:** remove apenas `context-mode` e `ai-memory` de `.mcp.json`, o hook `rtk hook claude` de `.claude/settings.local.json` e o bloco `# --- Minerva Workspace Shield ---` de `.gitignore`.
4. **Protege sua documentação:** remove `docs/ports.md` e templates intactos, mas preserva `docs/spec.md` e `docs/architecture.md` editados (a menos que `--purge-docs` seja informado).
