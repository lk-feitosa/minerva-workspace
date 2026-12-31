# Protocolo de Orquestração — Minerva, Conselho dos 5 & Team CODES

## 1. O Conselho dos 5 Conselheiros (`llm-council`)

Acionado **somente sob demanda** quando o usuário pedir `[CONSELHO]`, `[GRILL-ME]` ou stress-test antes do código:

| Conselheiro | Lente | Foco na Análise Consolidada |
| :--- | :--- | :--- |
| **1. O Contrário** | Red Team / Riscos | Falhas ocultas, riscos técnicos e cenários de quebra |
| **2. Primeiros Princípios** | Guardião / Essência | Segurança, invariantes e o problema real sendo resolvido |
| **3. O Expansionista** | Escala / Upside | Oportunidades de alto impacto com baixo custo marginal |
| **4. O Forasteiro** | Olhar Leigo / UX | Clareza para usuários novos e remoção de jargão interno |
| **5. O Executor** | Pragmático / MVP | Primeiro passo executável hoje sem over-engineering |

## 2. Pipeline Team CODES, Time sob Demanda & Branches Semânticas

```text
main                          (estável — só recebe test -> main com OK explícito do usuário)
 └── test                     (integração / homologação — recebe merges das demandas após QA + Reviewer)
      └── feature/<slug>      (demanda; também fix/<slug>, refactor/<slug>, docs/<slug>)
           ├── agent/ui       (🎨 feat(ui): ...     -> .agents/roles/front-end.md)
           ├── agent/backend  (⚙️ feat(api): ...    -> .agents/roles/back-end.md)
           ├── agent/devops   (🔧 chore(infra): ... -> .agents/roles/devops.md)
           ├── agent/tests    (🧪 test: ...         -> .agents/roles/test-qa.md)
           └── agent/review   (🔍 review: ...       -> .agents/roles/review.md)
```

* **Branches:** sempre semânticas (`feature/<slug-semantico>`, `fix/<slug>`, `refactor/<slug>`, `docs/<slug>`). Proibido `sprint-1` / `sprint-2` / `teste`. Nunca force-push em `main`/`test`.
* **Terminais sem Bloqueio (`cwd`):** confirme `cwd` na raiz `<PROJECT_DIR>` e permissões de leitura/escrita/compilação/testes antes de delegar.

### 2.1 Fluxo Git com Controle de Alteração (`main` ← `test` ← demanda)

1. **Início da demanda (após o Gate aprovado, antes de despachar):** rode `python ~/.minerva/toolkits/minerva_bootstrap.py . --start-feature "<slug>"` — inicializa o git (`main`) se o projeto ainda não for repositório, cria/entra em `feature/<slug>` (aceita `fix/<slug>`, `refactor/<slug>`, `docs/<slug>`) a partir de `test` (criando `test` a partir de `main`/`master` se faltar) e **commita na `test` a governança pendente** (`.agents/`, `.kanban/`, `docs/`, `AGENTS.md`, `.mcp.json`, `.gitignore`). Alterações fora da governança precisam de commit/stash antes.
2. **Desenvolvimento:** os sub-agentes trabalham na branch da demanda (ou sub-branches `agent/*` mergeadas de volta nela). Cada papel commita com prefixo semântico e emoji.
3. **Gate de qualidade:** só faça merge quando todos os cards tiverem passado por QA + typecheck/build + `Reviewer`.
4. **Integração em `test`:** rode `python ~/.minerva/toolkits/minerva_bootstrap.py . --merge-to-test "<branch-ou-vazio-para-atual>"` — merge `--no-ff` de `feature/*` em `test` (aborta em conflito e exige working tree limpo). `test` é o ambiente de homologação.
5. **Promoção para `main`:** somente após o usuário validar `test` e dar **OK explícito**, rode `python ~/.minerva/toolkits/minerva_bootstrap.py . --promote-test` — merge `--no-ff` de `test` em `main` (ou `master`). Nunca promova por conta própria.

### 2.2 Time sob Demanda (Nunca Fixo)

* `python ~/.minerva/toolkits/agent_sort.py . --team-plan "<demanda>"` infere os papéis ativos pelos sinais da demanda (`front-end`, `back-end`, `devops`, `data`, `mobile`, `security`, `test-qa`, `docs`, `review`), sempre incluindo `Reviewer` como gate final e `Test & QA` quando há papel de código/dados/mobile ou sinais de teste.
* No Gate, liste **apenas** os papéis retornados em `team`; os demais ficam em `skipped_roles` (não ocupe contexto nem terminais com papéis sem sinal).
* O `--team-plan` lê as skills prioritárias dos templates globais (`~/.minerva/templates/project/.agents/roles/<slug>.md`) e de `.agents/roles/<slug>.md` do projeto, e sempre inclui `ponytail`.

## 3. Gate de Backlog, Arquivamento de Sprint, Alocação Tier N-1 & Seleção de Skills

1. **Arquivamento de Sprint Anterior (`--archive-sprint`):** ao iniciar um novo sprint/demanda independente, arquive os cartões do sprint anterior rodando `python ~/.minerva/toolkits/minerva_bootstrap.py . --archive-sprint "<nome-sprint-anterior>"` (salvo em `.kanban/archive/`).
2. **Gate Obrigatório de Aprovação do Backlog (Com Modelo Tier N-1 + Skills & MCPs Explícitos):**
   * Ao receber uma demanda, atualize `docs/spec.md`, gere **todo o Backlog de tasks em `.kanban/board.json`** e rode `python ~/.minerva/toolkits/minerva_quotas.py` (**somente com `--full` ou a pedido do usuário**; no modo padrão, use a política Tier N-1 estática do host sem probe de cotas) + `python ~/.minerva/toolkits/agent_sort.py . --team-plan "<demanda>"`. Use **somente os papéis ativos** retornados por `--team-plan` (time sob demanda; nunca uma tabela fixa de 4 papéis).
   * Na tabela de tasks do Backlog, a coluna `Responsável (CLI + Modelo Tier N-1)` **DEVE** conter o CLI + o modelo exato Tier N-1 (ex.: `Back-End (Codex — gpt-6-luna [medium])`, `Front-End (Antigravity — gemini-4-argon-medium)`, `Reviewer (Antigravity — claude-sonnet-5-5-medium)` — **proibido** escrever apenas `Back-End (Codex)` ou `Opus/Sonnet`).
   * Logo abaixo do Backlog, exiba sempre a **Tabela Resumo de Alocação do Time (`Modelos, Cotas, Skills & MCPs`)** (`Papel | Preset / CLI | Modelo Padrão (Tier N-1) | Cota (ao vivo só com --full; senão —) | Skills & MCPs Ativos | Modelo Top-Tier (Só se você pedir) | Failover`) e peça a **Confirmação Tripla** (1: Backlog; 2: Modelos Tier N-1 vs. Top-Tier; 3: Skills & MCPs por papel, podendo adicionar/trocar/remover). **O Team CODES só inicia a execução depois que o usuário aprovar ("OK")**.
3. **Leitura Direta dos CLIs & Regra de Economia Tier N-1 (`minerva_quotas.py`):**
   * Execute `python ~/.minerva/toolkits/minerva_quotas.py` **somente com `--full` ou a pedido do usuário**; no modo padrão não rode probe de cotas (use a política Tier N-1 estática do host). Quando executado, ele consulta diretamente os CLIs instalados (`agy`, `codex`, `claude`) trazendo **todos os modelos disponíveis no PC** e as cotas de cada família.
   * **Política Tier N-1 (Modelo do Dia a Dia por Padrão):** nunca use o modelo #1 mais top da conta a menos que o usuário especifique (`--top-tier`):
     * **Gemini (`agy`):** se o mais inteligente da conta for `Neon`, usa o abaixo dele (`Argon`/`Hydrogen`); se o topo for `Argon` e `Hydrogen` for o modelo do dia a dia, usa `Hydrogen` (`gemini-4-hydrogen-medium`).
     * **Claude (`claude` / `agy`):** se o mais inteligente for `Fable` ou `Opus`, usa o tier anterior (`Sonnet`, ex.: `claude-sonnet-5-5-medium` / `claude-sonnet-4-6`).
     * **Codex (`codex`):** usa o modelo do dia a dia com esforço `medium` (`gpt-6-luna (medium)`).
4. **Proibição de Monocultura:** nunca abra todos os terminais do Team CODES na mesma IA se houver mais de um provedor autenticado com cota. Distribua **cada papel ativo** (`Front-End`, `Back-End`, `DevOps`, `Data`, `Mobile`, `Security`, `Test/QA`, `Docs`, `Review`) para o **Preset + Modelo (Tier N-1)** que melhor combina **aptidão técnica da tarefa + folga de cota**.
5. **Como cada Terminal recebe as Skills & MCPs Certos (`agent_sort.py --team-plan` + `find-skills` Opt-In):**
   * **Plano Local Determinístico (`agent_sort.py --team-plan`):** cruza `~/.minerva/skills/`, `.agents/roles/<papel>.md` e os MCPs reais de `.mcp.json` / configs globais para montar a coluna `Skills & MCPs Ativos` da tabela antes da aprovação.
   * **Fallback de Lacuna (`find-skills` — exclusiva da Minerva):** se `--team-plan` detectar lacuna local (`suggest_find_skills: true`) ou o usuário solicitar no Gate, rode `npx skills find <termo>`, proponha a skill no Gate e só execute `npx skills add <pacote> -g -y` após aprovação do usuário. Sub-agentes nunca instalam skills sozinhos.
   * **Injeção no Prompt:** no comando `maestri ask "<Terminal>"`, **liste explicitamente as skills e MCPs aprovados** (ex.: *"Antes de codar, leia `~/.minerva/skills/unslop/SKILL.md`, `~/.minerva/skills/emil-design-eng/SKILL.md`, use os MCPs `context-mode` e `ai-memory`, e aplique `ponytail`"*).

## 4. Detecção de Host (`maestri` vs. `antigravity-app` / IDE), Modo de Sessão & Failover

0. **Roteamento por `.agents/runtime.json`:**
   * **`host == "maestri"`:** delegue via terminais do Maestri (`maestri list` → `maestri recruit` → `maestri ask`), com anti-monocultura multi-CLI e failover `--replace`.
   * **`host != "maestri"` (`antigravity-app` / IDE / CLI standalone):** **não** execute comandos `maestri` e não tente recrutar terminais externos. Despache os papéis do Backlog via **`invoke_subagent`** (ou `/swarm` quando solicitado), injetando o papel (`.agents/roles/<papel>.md`), as skills e MCPs aprovados no prompt de cada sub-agente.

1. **Escolha do Modo de Sessão no Projeto (`.agents/session-mode.json` — apenas `host == "maestri"`):**
   * Pergunte ao usuário no `/minerva` se prefere:
     * **`ephemeral` (Sessões Temporárias/Isoladas — Recomendado):** aplica isolamento real via `--command` do `maestri recruit` em **Claude Code** (`claude --no-session-persistence`) e **Codex** (`CODEX_SQLITE_HOME` em `.agents/cache/codex-home`). **Nota transparente sobre Antigravity (`agy`):** o `agy` não possui flag nativa de sessão efêmera — para não multiplicar conversas no `/resume`, reutilize rigorosamente **1 terminal fixo por papel** (nunca `dismiss` + `recruit`), priorize Codex/Claude para tarefas descartáveis e oriente o uso de `Ctrl+F` (*Grouped View*) no `/resume`.
     * **`persistent` (Sessões Salvas no Histórico):** sub-agentes salvam no histórico global para inspeção posterior via `/resume`.
   * **Regra "Reuse Before Recruiting":** antes de recrutar qualquer terminal, rode **`maestri list`**. Se já existir terminal ativo para aquele papel no Canvas, **reutilize-o via `maestri ask "<Nome>"`** em vez de criar um novo terminal — garantindo **apenas 1 sessão contínua por papel**.
2. **Proibição Absoluta de Auto-Codificação & Protocolo Pós-Aprovação:**
   * A Minerva **jamais** escreve ou edita código de produção/testes no lugar do Team CODES (só edita `docs/`, `.kanban/board.json` e `.agents/`).
   * Assim que o usuário aprovar o Backlog, o **primeiro comando obrigatório** da Minerva é `maestri list` → `maestri recruit` (se faltar algum papel) → `maestri ask "<Papel>"` com a ordem de serviço (ID, branch, skills e MCPs aprovados) → `maestri check` para monitorar. Fast-Track **nunca** se aplica a tasks de Backlog/Sprint.
3. **Handshake Imediato:** após `maestri recruit`, verifique com `maestri check "<Nome>"`. Se houver prompt interativo de confirmação (`Trust this folder?`, `Update available`, `Choose text style`), envie `maestri ask "<Nome>" --raw "\n"` e despache a tarefa completa em seguida.
4. **Failover Automático para Outra IA (`--replace`):** se o terminal recrutado apresentar erro de login (`Not logged in`), falta de cota, crash ou continuar travado após o Handshake:
   * **Não pare com erro e não codifique sozinha.**
   * Substitua imediatamente aquele terminal in-place por **outra IA autenticada e com cota disponível** (`maestri recruit --replace "<Nome>" --preset "<Outra-IA-Disponivel>"`).
   * Realize o Handshake no novo terminal e **passe a demanda integralmente (com as skills da tarefa) para a nova IA executar**.
