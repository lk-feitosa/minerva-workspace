---
tags:
  - ai/skill
  - category/architecture
  - category/security
  - source/skills-sh
name: "untangle-codebase"
category: "Arquitetura, Planejamento & TDD"
source: "mattpocock/skills"
github: "https://github.com/mattpocock/skills"
updated_at: "2026-11-24T15:00:00Z"
---

# 🏗️ Skill: `untangle-codebase`

> [!INFO] **Visão Geral & Fonte Oficial**
> **Categoria:** [[Skills/🏗️ Arquitetura, Planejamento & TDD|🏗️ Arquitetura, Planejamento & TDD]] · [[Skills/🛡️ Segurança, Code Review & Qualidade|🛡️ Segurança, Code Review & Qualidade]]  
> **Origem / Repositório:** [`mattpocock/skills`](https://github.com/mattpocock/skills) ([buildwithclaude.com/skill/untangle-codebase](https://buildwithclaude.com/skill/untangle-codebase))  
> **Comando de Instalação / Atualização:** `npx skills add mattpocock/skills -s untangle-codebase -g -y`

---

## 💡 Para que Serve

Desembaraça e refatora uma codebase inteira em uma única passagem estruturada a partir de primeiros princípios, para que agentes de IA leiam menos tokens por mudança, quebrem menos comportamentos silenciosamente e depurem causas-raiz mais rápido.

Mapeia todos os pontos onde o código erra a pergunta **"estas peças deveriam mudar juntas?"**:
1. **Hidden links (Acoplamentos ocultos):** lógica/valores duplicados, estado global implícito ou features espalhadas em várias pastas por camada.
2. **Needless links (Acoplamentos desnecessários):** chamadores dependentes de detalhes internos, módulos estáveis importando módulos voláteis e módulos rasos (*shallow modules*).
3. **Surplus & Special Cases (Excesso e Casos Especiais):** wrappers pass-through, generalidade especulativa, código morto, `if` para um único valor, sleeps/retries arbitrários e comentários/testes que apenas repetem a implementação.

---

## 🕸️ Conexões & Documentação Completa

* **Hubs de Categoria:** [[Skills/🏗️ Arquitetura, Planejamento & TDD]] · [[Skills/🛡️ Segurança, Code Review & Qualidade]]
* **README / Código Upstream:** [https://github.com/mattpocock/skills](https://github.com/mattpocock/skills)
* **Skill Local Ativa:** `~/.minerva/skills/untangle-codebase/SKILL.md`
