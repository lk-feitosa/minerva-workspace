---
name: minerva-clean
description: "Remove todos os artefatos da Minerva de um projeto (/minerva-clean ou /minervaend) de forma cirurgica e segura, preservando codigo-fonte, outros MCPs e docs autorais."
user-invocable: true
---

# Minerva Clean — Remover a Minerva do Projeto (`/minerva-clean` / `/minervaend`)

Quando o usuário pedir **`/minerva-clean`**, **`/minervaend`** ou pedir para remover/desinstalar a Minerva de um projeto:

## 1. Confirmação Rápida
Confirme com o usuário se deseja:
- **Limpeza Padrão (Recomendada):** remove `.agents/`, `.kanban/`, `.maestri/ports.json`, `.maestri/activity.json`, `AGENTS.md` (se for da Minerva), as entradas `context-mode` e `ai-memory` do `.mcp.json`, o hook `rtk hook claude` do `.claude/settings.local.json`, o bloco `Minerva Workspace Shield` do `.gitignore` e `docs/ports.md` + templates `docs/` não editados — **preservando `docs/spec.md` e `docs/architecture.md` se já tiverem conteúdo do projeto**, e encerrando os servidores do Painel/Kanban ligados a este projeto.
- **Limpeza Total (`--purge-docs`):** remove tudo acima **incluindo** `docs/spec.md`, `docs/architecture.md` e `docs/adr/`.

## 2. Execução Determinística
Após confirmação do usuário, execute na raiz do projeto:

- **Limpeza Padrão:**
  ```bash
  python ~/.minerva/toolkits/minerva_bootstrap.py . --clean
  ```
- **Limpeza Total (se o usuário pedir para apagar `docs/` também):**
  ```bash
  python ~/.minerva/toolkits/minerva_bootstrap.py . --clean --purge-docs
  ```
*(No Windows PowerShell, se `~` não expandir: `python "$HOME/.minerva/toolkits/minerva_bootstrap.py" . --clean`)*

## 3. Resumo Final
Informe exatamente o que foi parado, removido, limpo cirurgicamente e quais arquivos em `docs/` foram preservados (caso existam).
