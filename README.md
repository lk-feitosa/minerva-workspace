<div align="center">

<img src="assets/logo.png" alt="Minerva Logo" width="200" style="border-radius: 20px; box-shadow: 0 8px 24px rgba(0,0,0,0.4);" />

# Minerva & AI Agents Ecosystem

**Init Unificado para Múltiplos Agentes de IA (`/minerva-setup` & `/minerva`), Raiz Global Única (`~/.minerva`), Economia de Contexto por Projeto & Cofre PT-BR para Obsidian.**

**[Português](README.md)** | **[English](README.en.md)**

[![Platform: Windows | Linux | macOS](https://img.shields.io/badge/platform-Windows%20|%20Linux%20|%20macOS-informational.svg?style=flat-square)](#-instalação-no-pc-1x-por-máquina)
[![skills.sh](https://skills.sh/b/lk-feitosa/minerva-workspace)](https://skills.sh/lk-feitosa/minerva-workspace)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg?style=flat-square)](LICENSE)

</div>

---

## Por que este projeto existe?

O ecossistema de IA muda toda semana e cada CLI ou editor cria sua própria pasta isolada (`~/.claude`, `~/.codex`, `~/.gemini`, `~/.agents`). Para quem está começando agora — ou alterna entre vários modelos no dia a dia — isso obriga a baixar as mesmas skills repetidas vezes, reconfigurar MCPs e repetir regras em cada ferramenta e projeto.

O **`minerva-workspace`** foi criado para ser esse **`init` centralizado em `~/.minerva`**:

1. **Raiz global única (`~/.minerva` / `%USERPROFILE%\.minerva`):** você instala uma vez via **`/minerva-setup`** (ou `setup.ps1`/`setup.sh`) e o instalador vasculha **skills e MCPs antigos** já presentes no PC (migrando e mesclando sem duplicar), baixa todas as skills curadas via `skills.sh` e conecta **Claude Code**, **Codex**, **Antigravity / Gemini CLI** e **[Maestri](https://www.themaestri.app/pt-br)** para apontarem para o mesmo diretório.
2. **Ativação enxuta por projeto (`/minerva`):** fora de um repositório seu terminal segue limpo; ao abrir qualquer projeto, basta selecionar a **Persona Minerva** e digitar **`/minerva`** para rodar o bootstrap determinístico no **modo padrão (governança enxuta, ~1-2s)**: `.gitignore`, `.agents/`, `docs/`, `.mcp.json`, `ponytail`, `ai-memory`, `context-mode`, `.kanban/board.json`, sem subir servidores nem consultar cotas. Quando quiser o Painel `:3333` + Kanban `:3334` + cotas + Portais no Maestri, use **`/minerva --full`**.
3. **Orquestração multi-modelo (Anti-Monocultura + Failover Automático de IA):** ao delegar demandas para o **Team CODES**, a Minerva consulta diretamente os CLIs instalados para escolher o melhor modelo por papel de acordo com suas **contas e cotas reais** (sem abrir um time inteiro na mesma IA) e, se um terminal falhar, **troca automaticamente para outra IA disponível** e repassa a demanda (sem dar erro e sem codar sozinha).

---

## Comandos da Skill (`skills.sh`)

Ao instalar pelo `skills.sh` (`npx skills add lk-feitosa/minerva-workspace -g -y`), você recebe os comandos (`/` commands) abaixo:

| Comando | Onde Usar | Função |
| :--- | :--- | :--- |
| **`/minerva-setup`** | **1x no PC** (Qualquer terminal) | Clona/atualiza `~/.minerva`, migra skills e MCPs antigos sem duplicar, cria junctions nos CLIs e baixa todo o catálogo + `painel-agents` e `kanban-agents`. |
| **`/minerva`** | **No Workspace de cada Projeto** | **Modo padrão enxuto (~1-2s):** detecta o host (`Maestri` ou `Antigravity App / IDE / CLI`), cria a governança (`MINERVA.md`, `roles/`, `docs/`, `.mcp.json` com `context-mode` + `ai-memory`, `.kanban/board.json`, `.agents/skills.json`), ativa `ponytail` e orquestração por sub-agentes / Team CODES com Gate Triplo. **Não** sobe Painel/Kanban nem consulta cotas. `--lite`/`--no-services` seguem aceitos como sinônimos legados. |
| **`/minerva --full`** | **No Workspace (Opt-in UI + Cotas)** | Faz o bootstrap padrão e **também** sobe/recupera o Painel `:3333+`, o Kanban `:3334+`, os Portais Maestri e consulta as cotas dos CLIs. Grava `mode: "full"` em `.agents/runtime.json`. |
| **`/minerva-clean`** | **No Workspace do Projeto** | Remove de forma cirúrgica os artefatos da Minerva do projeto (`--clean` / `/minervaend`), preservando código e `docs/` autorais. |
| **`/painel-agents`** | Projeto / Global | Abre, consulta cotas ou faz auto-heal do **Painel de Agentes** (`http://127.0.0.1:3333`). |
| **`/kanban-agents`** | Projeto | Abre ou gerencia o **Kanban Minimalista** do projeto (`http://127.0.0.1:3334` / `.kanban/board.json`). |

---

## Estrutura Global (`~/.minerva`)

```text
~/.minerva/ (ou %USERPROFILE%\.minerva -> raiz única no PC)
│
├── skills/                            <-- Todas as skills centralizadas (5 autorais + 20 pacotes via skills.sh)
│   ├── minerva-setup/                 <-- /minerva-setup (Configuração global do PC)
│   ├── minerva/                       <-- /minerva (Bootstrap & orquestração multi-host de projeto)
│   ├── minerva-clean/                 <-- /minerva-clean (Remove a Minerva do projeto com segurança)
│   ├── painel-agents/                 <-- /painel-agents (Painel :3333)
│   └── kanban-agents/                 <-- /kanban-agents (Kanban :3334)
├── templates/project/                 <-- Modelos do /minerva (.agents/, docs/, .kanban/, .mcp.json, rtk)
├── skills-manifest.json               <-- Lista única oficial de skills (sem divisão core/full)
├── mcp_config.json                    <-- Servidores MCP globais (ai-memory, rea, agent-desktop)
├── toolkits/                          <-- minerva_bootstrap.py, minerva_quotas.py, agent_sort.py & statusline
├── setup.bat                          <-- Instalador Windows (CMD)
├── setup.ps1                          <-- Instalador Windows (PowerShell)
└── setup.sh                           <-- Instalador Linux & macOS
```

---

## Instalação no PC (1x por Máquina)

### Opção A — Via `skills.sh` + `/minerva-setup`:
```bash
npx skills add lk-feitosa/minerva-workspace -g -y
```
Em seguida, abra seu agente no terminal e digite **`/minerva-setup`**.

### Opção B — Clone Direto + Script Nativo:

**Windows (PowerShell):**
```powershell
git clone https://github.com/lk-feitosa/minerva-workspace.git $HOME\.minerva
cd $HOME\.minerva
.\setup.ps1
```

**Linux / macOS:**
```bash
git clone https://github.com/lk-feitosa/minerva-workspace.git ~/.minerva
cd ~/.minerva
chmod +x setup.sh && ./setup.sh
```

**O que o `/minerva-setup` (`setup.ps1` / `setup.sh`) faz automaticamente:**
1. **Migra Skills sem duplicar:** vasculha `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/config/skills` e `~/.agents/skills`, movendo para `~/.minerva/skills` e descartando cópias repetidas.
2. **Sincroniza MCPs Globais sem duplicar:** mescla os MCPs globais (`ai-memory`, `rea`, `agent-desktop`) em `~/.gemini/mcp_config.json` e `~/.claude.json` preservando qualquer MCP que você já tenha configurado (enquanto o `context-mode` fica isolado no `.mcp.json` de cada projeto).
3. **Instala todo o catálogo:** baixa os 20 pacotes do `skills-manifest.json` via `npx skills add` e verifica/clona `painel-agents` e `kanban-agents` em `~/.minerva/tools/`.
4. **Links de skills no Antigravity/Gemini:** cria links por skill em `~/.gemini/skills`, `~/.gemini/antigravity/skills` e `~/.gemini/antigravity-cli/skills`, preservando skills de terceiros já instaladas. **Já tinha instalado antes?** Rode `/minerva-setup` (ou `setup.ps1`/`setup.sh`) de novo para criar esses links e reinicie o Antigravity App.

> **Pré-requisitos:** Python 3.8+ (recomendado 3.10+; no Windows pode ser `python`, `py -3` ou `python3`) para o `/minerva` e, no `--full`, para Painel/Kanban; Node.js/npx para instalar skills e os MCPs; Git para o fluxo de branches.

---

## Como Usar em um Novo Projeto (Passo a Passo)

Sempre que abrir um projeto novo ou existente:

1. **Passo 1 — Abra o terminal/chat na raiz do projeto:** funciona no **[Maestri Canvas](https://www.themaestri.app/pt-br)** (selecione a Role **"Minerva - Orquestrador Central"**), no **Antigravity App**, em IDEs ou terminais CLI standalone.
2. **Passo 2 — Rode `/minerva`:** o `minerva_bootstrap.py` detecta o ambiente real em `.agents/runtime.json` (`maestri` vs. `antigravity-app` / `cli-standalone`), grava o modo (`governance` por padrão) e adapta a orquestração automaticamente. Use `/minerva --full` somente quando quiser Painel + Kanban + cotas.

> **Nova conversa no mesmo projeto (Antigravity App, IDE ou CLI):** a governança vive em disco (`.agents/`, `AGENTS.md`, `docs/`, `.kanban/`, `ai-memory`), então **não é preciso recriar nada**. O agente que carrega `AGENTS.md`/`.agents/MINERVA.md` continua de onde parou; se a persona Minerva não estiver ativa na nova conversa (ou o `/` não listar `minerva`), rode `/minerva` de novo (rápido/idempotente, ~1-2s: não sobrescreve docs, board nem roles e no modo padrão não sobe serviços) ou peça **"siga `.agents/MINERVA.md`"**. Se o comando não existir, rode `/minerva-setup` e reinicie o app.

### O que `/minerva` (modo padrão) executa no workspace:
1. **Bootstrap em 1 comando (`minerva_bootstrap.py`):** detecta o host e grava `.agents/runtime.json` (`mode: "governance"`), blinda `.gitignore`, cria `.agents/` (`AGENTS.md`, `MINERVA.md`, `roles/` para todos os papéis sob demanda), `docs/` (`spec.md`, `architecture.md`, `adr/`), `.kanban/board.json` e classifica as skills do projeto em `.agents/skills.json` (**DAILY vs. LIBRARY** via `agent_sort.py`, só quando ausente/desatualizado).
2. **Economia de Tokens Ativa:** configura `.mcp.json` local (`context-mode` + `ai-memory`), ativa o hook local do `rtk` em `.claude/settings.local.json` (se instalado e aplicável) e aplica a skill **`ponytail`** (diffs mínimos, sem código especulativo).
3. **Sem servidores por padrão:** **não** sobe Painel/Kanban, **não** consulta cotas e **não** toca em portais Maestri. O Kanban vive em `.kanban/board.json` (editado pela Minerva em tempo real). O time é orquestrado via sub-agentes nativos (ou Team CODES no Maestri) com handoffs curtos. *(Para remover a Minerva do projeto depois, use `/minerva-clean`.)*
4. **Templates preservados:** rodar `/minerva` de novo não sobrescreve `.agents/MINERVA.md`, `roles/*.md`, `docs/`, `AGENTS.md` nem `.kanban/board.json`; use `--force` se quiser re-sincronizar os templates de governança (`.agents/` e `AGENTS.md`; `docs/` e `board.json` nunca são sobrescritos).
5. **Gate Obrigatório de Backlog, Fluxo Git `feature/* → test → main` + Arquivamento de Sprint Anterior (`--archive-sprint`):** ao receber uma demanda, arquiva o sprint anterior em `.kanban/archive/`, cria **todo o Backlog de tasks em `.kanban/board.json`** e **aguarda sua aprovação do Backlog ("OK")** antes de o time iniciar qualquer task. Após o OK, `--start-feature "<slug>"` inicializa o git se necessário, commita a governança pendente na `test` e cria `feature/<slug>`; após QA + build + Reviewer, `--merge-to-test` integra em `test`; e `test → main` ocorre só via `--promote-test` depois de sua aprovação explícita.
6. **Time sob Demanda + Descoberta, Aprovação e Injeção de Skills & MCPs (`agent_sort.py --team-plan` + `find-skills` Opt-In):** antes do time começar, a Minerva infere os papéis ativos pelos sinais da demanda (ex.: UI+API → Front-End, Back-End, Test & QA e Reviewer; só docs → Docs & Spec e Reviewer), gera a tabela do sprint com modelo (Tier N-1), skills e MCPs reais de cada papel ativo (Local-First) para você aprovar, complementar ou remover no Gate — acionando **`find-skills`** (`npx skills find`) apenas sob lacuna local ou pedido seu, e nunca instalando sem aprovação.

### O que `/minerva --full` (opt-in) adiciona:
1. **Painel (`3333+`), Kanban (`3334+`) & Isolamento Multi-Projeto:** sobe/recupera os dois servidores em background isolados para o projeto atual (se você abrir vários workspaces simultâneos, cada projeto ganha suas próprias portas livres automaticamente — ex.: `3333/3334`, `3335/3336` — sem colidir nem misturar `dados.json`/`board.json`). No **Maestri**, reutiliza/recarrega portais existentes sem duplicar janelas; no **Antigravity App / IDE**, roda standalone sem tocar em terminais ou workspaces de outros projetos.
2. **Todos os Modelos & Cotas Direto dos CLIs + Política Tier N-1 (`minerva_quotas.py` — Anti-Monocultura):** consulta diretamente os CLIs instalados no PC (`agy`, `codex`, `claude`) para listar **todos os modelos disponíveis** e escolhe por padrão o **Tier N-1 / modelo do dia a dia** de cada conta (ex.: `Hydrogen` abaixo do `Neon`/`Argon` no Gemini; `Sonnet` abaixo do `Fable`/`Opus` no Claude; esforço `medium` no Codex), reservando o modelo mais top apenas para quando você especificar (`--top-tier`), **sem abrir um time inteiro da mesma IA**.
3. **Escolha de Sessões Temporárias (`ephemeral`) vs. Salvas (`persistent`) + Failover Automático de IA (Maestri):** pergunta se você quer **sessões temporárias isoladas em `.agents/cache/`** (para que o `/resume` do seu CLI global nunca fique poluído com sessões dos sub-agentes) ou **sessões normais salvas no histórico** (1 por papel com *Reuse Before Recruiting*). Se uma IA falhar no terminal do Maestri, **substitui automaticamente in-place (`--replace`) por outra IA com cota e repassa a demanda** (sem dar erro e sem codar sozinha).
4. **Serviços já em execução:** rodar `/minerva` padrão depois de um `--full` **não para** Painel/Kanban que já estavam rodando; o script avisa as URLs ativas e grava `services_running` em `.agents/runtime.json`. Para encerrar, use `/minerva-clean` (ou feche os processos).

### O que a Minerva responde ao concluir o `/minerva`:

1. O checklist e os caminhos exatos criados no workspace (`.gitignore`, `.agents/`, `docs/`, `.mcp.json`, `rtk`, `skills.json`, `.kanban/board.json`) e o modo gravado em `.agents/runtime.json`. No modo `--full`, também as URLs reais do Painel `:3333+` e do Kanban `:3334+`.
2. No modo `--full` (inclusive no Maestri): a **tabela ao vivo de Contas, Modelos e Cotas** puxada direto dos seus CLIs (`agy`, `codex`, `claude`) com a sugestão **Anti-Monocultura + Failover** adaptada ao host real e aos papéis ativos do time sob demanda. No modo padrão, apenas a alocação Tier N-1 estática do host (sem probe de cotas).
3. **Pergunta para iniciar o trabalho:** **Qual é a primeira demanda ou funcionalidade que vamos construir?** (No modo `--full` no Maestri, também o modo de sessão: `ephemeral` recomendado ou `persistent`.)

---

## Mapa Completo de Endereços, Pastas & Portas (Onde Tudo Fica Salvo)

| Item | Caminho / Endereço Local | Escopo |
| :--- | :--- | :--- |
| **Raiz Única da Minerva** | `~/.minerva` (`%USERPROFILE%\.minerva`) | Global (PC) |
| **Skills Centralizadas** | `~/.minerva/skills` *(conectada via junction a `~/.claude/skills`, `~/.codex/skills`, `~/.gemini/config/skills` e `~/.agents/skills`; links por skill em `~/.gemini/skills`, `~/.gemini/antigravity/skills` e `~/.gemini/antigravity-cli/skills`)* | Global (PC) |
| **MCPs Globais** | `~/.minerva/mcp_config.json` *(mesclado em `~/.gemini/mcp_config.json` e `~/.claude.json`)* | Global (PC) |
| **Painel de Agentes (Web / Portal)** | `http://localhost:3333` *(opcional, somente com `/minerva --full`; código em `~/.minerva/tools/painel-agents`)* | Servidor Local |
| **Kanban Minimalista (Web / Portal)** | `http://localhost:3334` *(opcional, somente com `/minerva --full`; código em `~/.minerva/tools/kanban-agents`)* | Servidor Local |
| **Governança, Roles & Leis (`/minerva`)** | `<PROJETO>/.agents/MINERVA.md`, `.agents/AGENTS.md`, `.agents/roles/` | Por Projeto |
| **Skills Ativas & Modo de Sessão** | `<PROJETO>/.agents/skills.json` & `<PROJETO>/.agents/session-mode.json` (cache em `.agents/cache/`) | Por Projeto |
| **Especificação, Arquitetura & ADRs** | `<PROJETO>/docs/spec.md`, `<PROJETO>/docs/architecture.md`, `<PROJETO>/docs/adr/` | Por Projeto |
| **Dados do Quadro Kanban do Projeto** | `<PROJETO>/.kanban/board.json` | Por Projeto |
| **MCPs & Economia de Contexto do Projeto** | `<PROJETO>/.mcp.json` (`context-mode` + `ai-memory`) & `<PROJETO>/.claude/settings.local.json` (`rtk`) | Por Projeto |

### Como Limpar o Contexto da Minerva sem Perder as Conexões ou o Estado do Projeto

Quando a janela de contexto da Minerva encher após várias sprints (ou ao abrir uma nova conversa no mesmo projeto), **você não perde nada ao limpar a conversa**, pois a identidade e o estado vivem nos arquivos do projeto (`.agents/MINERVA.md`, `docs/spec.md`, `.kanban/board.json`, `.ai-memory/`) e na Role do Maestri. No Antigravity App/IDE, a nova conversa continua a partir desses arquivos; rodar `/minerva` de novo é opcional e idempotente:

1. **Limpeza Total Mantendo as Cordas no Maestri *(Recomendado)*:**
   * No **mesmo terminal** da Minerva no Maestri Canvas (para manter as cordas/*ropes* conectadas ao Team CODES), confirme que a Role **`Minerva - Orquestrador Central`** está selecionada no topo.
   * Digite **`/clear`** (ou **`/new`**, ou clique em **Restart** no terminal) e em seguida digite **`/minerva`** (ou envie direto sua próxima demanda). Ela reiniciará com **0% de contexto**, carregando automaticamente `.agents/MINERVA.md`, `docs/spec.md` e `.kanban/board.json`.
2. **Compactação Rápida (`/compact`):**
   * Digite **`/compact`** no terminal para resumir o histórico antigo e liberar a janela de contexto sem encerrar a conversa atual.

---

## Adicionais Oficiais & Repositórios Parceiros

Documentação completa de instalação e recursos avançados vive nos repositórios oficiais:

| Projeto | Porta | Papel no Ecossistema | Repositório Oficial |
| :--- | :--- | :--- | :--- |
| **Painel de Agentes** | `127.0.0.1:3333` | Telemetria passiva, cotas 3D, logs e grafo de arquitetura ao vivo | [`lk-feitosa/painel-agents`](https://github.com/lk-feitosa/painel-agents) |
| **Kanban Agents** | `127.0.0.1:3334` | Quadro ágil minimalista offline salvo em `.kanban/board.json` por projeto | [`lk-feitosa/kanban-agents`](https://github.com/lk-feitosa/kanban-agents) |

---

## Créditos, Atribuições & Licenças

Todos os direitos de propriedade intelectual, marcas e códigos de terceiros pertencem integralmente aos seus respectivos autores originais. Lista completa com links oficiais em:  
**[CREDITS.pt-br.md](CREDITS.pt-br.md)** *(English: [CREDITS.md](CREDITS.md))*
