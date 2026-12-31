#!/usr/bin/env bash
# =======================================================
#   🐍 MINERVA ECOSYSTEM - LINUX / MACOS SETUP
# =======================================================
set -e

SKIP_SKILLS=0
SKIP_TOOLS=0

for arg in "$@"; do
  case "$arg" in
    --skip-skills) SKIP_SKILLS=1 ;;
    --skip-tools) SKIP_TOOLS=1 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
SKILLS_DIR="$SCRIPT_DIR/skills"
MANIFEST="$SCRIPT_DIR/skills-manifest.json"
MINERVA_HOME="$HOME/.minerva"

echo "======================================================="
echo "  🐍 MINERVA ECOSYSTEM - SETUP GLOBAL (~/.minerva)"
echo "======================================================="
echo "[*] Repositório: $SCRIPT_DIR"
echo ""

migrate_legacy_skills() {
  local legacy_dir="$1"
  [ -e "$legacy_dir" ] || [ -L "$legacy_dir" ] || return 0
  if [ -L "$legacy_dir" ]; then
    local resolved
    resolved="$(readlink -f "$legacy_dir" 2>/dev/null || true)"
    [ "$resolved" = "$SKILLS_DIR" ] && return 0
    rm -f "$legacy_dir"
    return 0
  fi
  [ "$legacy_dir" = "$SKILLS_DIR" ] && return 0

  echo "    [~] Vasculhando skills existentes em $legacy_dir..."
  mkdir -p "$SKILLS_DIR"
  for entry in "$legacy_dir"/*; do
    [ -e "$entry" ] || continue
    local name
    name="$(basename "$entry")"
    if [ ! -e "$SKILLS_DIR/$name" ]; then
      mv "$entry" "$SKILLS_DIR/$name"
      echo "        [+] Migrada para .minerva/skills/: $name"
    else
      rm -rf "$entry"
      echo "        [-] Duplicata ignorada/removida: $name"
    fi
  done

  if [ -z "$(ls -A "$legacy_dir" 2>/dev/null)" ]; then
    rmdir "$legacy_dir"
  else
    local backup="${legacy_dir}.backup.$(date +%Y%m%d%H%M%S)"
    mv "$legacy_dir" "$backup"
    echo "    [!] Arquivos extras preservados em: $backup"
  fi
}

ensure_link() {
  local link_path="$1"
  local target_path="$2"
  if [ "$link_path" = "$target_path" ]; then
    echo "    [=] Raiz canônica já configurada: $link_path"
    return 0
  fi
  mkdir -p "$(dirname "$link_path")"
  if [ -L "$link_path" ]; then
    local resolved
    resolved="$(readlink -f "$link_path" 2>/dev/null || true)"
    if [ "$resolved" = "$target_path" ]; then
      echo "    [=] Link ativo: $link_path -> $target_path"
      return 0
    fi
    rm -f "$link_path"
  elif [ -e "$link_path" ]; then
    echo "    [!] $link_path existe como pasta real. Pulando."
    return 0
  fi
  ln -s "$target_path" "$link_path"
  echo "    [+] Link criado: $link_path -> $target_path"
}

ensure_skill_entry_links() {
  local dir_path="$1"
  local source_skills_dir="$2"
  mkdir -p "$dir_path"
  if [ -L "$dir_path" ]; then
    local resolved
    resolved="$(readlink -f "$dir_path" 2>/dev/null || true)"
    [ "$resolved" = "$source_skills_dir" ] && return 0
  fi
  local created=0
  local failed=0
  local preserved_real=0
  local repaired=0
  for skill in "$source_skills_dir"/*; do
    [ -d "$skill" ] || continue
    local name link
    name="$(basename "$skill")"
    link="$dir_path/$name"
    if [ -L "$link" ]; then
      if [ -e "$link" ]; then continue; fi
      # Link quebrado: remove e recria abaixo.
      rm -f "$link" 2>/dev/null || true
      if [ -L "$link" ] || [ -e "$link" ]; then
        failed=$((failed + 1))
        continue
      fi
      repaired=$((repaired + 1))
    fi
    if [ -e "$link" ]; then
      preserved_real=$((preserved_real + 1))
      continue
    fi
    if ln -s "$skill" "$link" 2>/dev/null; then
      created=$((created + 1))
    else
      failed=$((failed + 1))
    fi
  done
  if [ "$created" -gt 0 ]; then
    echo "    [+] $created skills vinculadas em $dir_path (Antigravity/Gemini)"
  fi
  if [ "$repaired" -gt 0 ]; then
    echo "    [~] $repaired links quebrados recriados em $dir_path"
  fi
  if [ "$failed" -gt 0 ]; then
    echo "    [!] $failed links falharam em $dir_path (no Windows/Git Bash habilite Developer Mode ou rode como admin)"
  fi
  if [ "$preserved_real" -gt 0 ]; then
    echo "    [i] $preserved_real pastas reais preservadas em $dir_path (nao sao links para ~/.minerva/skills)"
  fi
}

echo "[1/6] Migrando layout antigo (.agents -> .minerva) e skills existentes..."
if [ -L "$HOME/.agents" ]; then
  rm -f "$HOME/.agents"
  echo "    [~] Removido link legado ~/.agents (substituído por ~/.minerva)"
elif [ -d "$HOME/.agents" ]; then
  migrate_legacy_skills "$HOME/.agents/skills"
fi

SKILL_TARGETS=(
  "$HOME/.codex/skills"
  "$HOME/.claude/skills"
  "$HOME/.gemini/config/skills"
  "$HOME/.agents/skills"
)
for st in "${SKILL_TARGETS[@]}"; do
  migrate_legacy_skills "$st"
done

echo ""
echo "[2/6] Criando raiz ~/.minerva e conectando CLIs sem duplicação..."
ensure_link "$MINERVA_HOME" "$SCRIPT_DIR"
for st in "${SKILL_TARGETS[@]}"; do
  ensure_link "$st" "$SKILLS_DIR"
done
# Antigravity/Gemini tambem leem estes diretorios; vincula skill por skill para nao esconder skills de terceiros ja presentes.
for ad in "$HOME/.gemini/skills" "$HOME/.gemini/antigravity/skills" "$HOME/.gemini/antigravity-cli/skills"; do
  ensure_skill_entry_links "$ad" "$SKILLS_DIR"
done

echo ""
echo "[3/6] Verificando dependências no PATH..."
command -v node >/dev/null 2>&1 && HAS_NODE=1 || HAS_NODE=0
if command -v python3 >/dev/null 2>&1 || command -v python >/dev/null 2>&1 || command -v py >/dev/null 2>&1; then
  echo "    [+] Python detectado"
else
  echo "    [-] Python não encontrado (necessário para /minerva e, no --full, para painel-agents / kanban-agents)"
fi
command -v git >/dev/null 2>&1 && HAS_GIT=1 || HAS_GIT=0
[ "$HAS_NODE" -eq 1 ] && echo "    [+] Node.js detectado" || echo "    [-] Node.js não encontrado"
[ "$HAS_GIT" -eq 1 ] && echo "    [+] Git detectado" || echo "    [-] Git não encontrado"
command -v rtk >/dev/null 2>&1 && echo "    [+] rtk detectado" || echo "    [i] Opcional: cargo install rtk (github.com/rtk-ai/rtk)"
command -v graphify >/dev/null 2>&1 && echo "    [+] graphify detectado" || echo "    [i] Opcional: uv tool install graphifyy"

if [ "$HAS_NODE" -eq 1 ] && [ -f "$SCRIPT_DIR/mcp_config.json" ]; then
  echo ""
  echo "[4/6] Sincronizando MCPs globais nos CLIs sem duplicar..."
  node -e '
    const fs = require("fs"), path = require("path"), os = require("os");
    const base = JSON.parse(fs.readFileSync(process.argv[1], "utf8")).mcpServers || {};
    const targets = [
      path.join(os.homedir(), ".gemini", "mcp_config.json"),
      path.join(os.homedir(), ".claude.json")
    ];
    for (const t of targets) {
      if (!fs.existsSync(t) && !t.endsWith("mcp_config.json")) continue;
      fs.mkdirSync(path.dirname(t), { recursive: true });
      let data = {};
      if (fs.existsSync(t)) {
        try { data = JSON.parse(fs.readFileSync(t, "utf8")); } catch { continue; }
      }
      data.mcpServers = data.mcpServers || {};
      let added = 0;
      for (const [k, v] of Object.entries(base)) {
        if (!data.mcpServers[k]) { data.mcpServers[k] = v; added++; }
      }
      delete data.mcpServers["kan"];
      delete data.mcpServers["magicpath"];
      fs.writeFileSync(t, JSON.stringify(data, null, 2) + "\n", "utf8");
      console.log("    [+]", t, "(+" + added + " novos, duplicatas ignoradas)");
    }
  ' "$SCRIPT_DIR/mcp_config.json"
fi

if [ "$SKIP_SKILLS" -eq 0 ] && [ "$HAS_NODE" -eq 1 ] && [ -f "$MANIFEST" ]; then
  echo ""
  echo "[5/6] Instalando todas as skills do projeto via skills.sh..."
  node -e '
    const fs = require("fs");
    const { execFileSync } = require("child_process");
    const m = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    for (const p of m.packages) {
      console.log("    ->", p.repo, "(" + p.skills.join(", ") + ")");
      try {
        execFileSync("npx", ["-y", "skills", "add", p.repo, "-s", ...p.skills, "-g", "-y"], { stdio: "inherit" });
      } catch (err) {
        console.warn("    [!] Aviso: falha ao instalar", p.repo, "-", err.message);
      }
    }
  ' "$MANIFEST"
else
  echo ""
  echo "[5/6] Instalação de skills pulada (--skip-skills ou Node ausente)."
fi

if [ "$SKIP_TOOLS" -eq 0 ] && [ "$HAS_GIT" -eq 1 ] && [ -f "$MANIFEST" ]; then
  echo ""
  echo "[6/6] Verificando repositórios companheiros (painel-agents & kanban-agents)..."
  mkdir -p "$SCRIPT_DIR/tools"
  if [ "$HAS_NODE" -eq 1 ]; then
    COMPANION_LINES=$(node -e '
      const m = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
      for (const c of (m.companion_repos || [])) console.log(c.name + "|" + c.url);
    ' "$MANIFEST")
  else
    COMPANION_LINES=$'painel-agents|https://github.com/lk-feitosa/painel-agents\nkanban-agents|https://github.com/lk-feitosa/kanban-agents'
  fi
  while IFS="|" read -r name url; do
    [ -z "$name" ] && continue
    override=""
    [ "$name" = "painel-agents" ] && override="${MINERVA_PAINEL_DIR:-}"
    [ "$name" = "kanban-agents" ] && override="${MINERVA_KANBAN_DIR:-}"
    if [ -n "$override" ] && [ -d "$override" ]; then
      echo "    [+] $name encontrado via env em $override"
    elif [ -n "${MINERVA_TOOLS_DIR:-}" ] && [ -d "$MINERVA_TOOLS_DIR/$name" ]; then
      echo "    [+] $name encontrado via MINERVA_TOOLS_DIR"
    elif [ -d "$PARENT_DIR/$name" ]; then
      echo "    [+] $name encontrado em $PARENT_DIR/$name"
    elif [ -d "$SCRIPT_DIR/tools/$name" ]; then
      echo "    [+] $name encontrado em $SCRIPT_DIR/tools/$name"
    else
      echo "    -> Clonando $url.git..."
      git clone "$url.git" "$SCRIPT_DIR/tools/$name"
    fi
  done <<< "$COMPANION_LINES"
fi

# Re-vincula apos instalar o catalogo em [5/6]: skills novas tambem entram nos diretorios do Antigravity/Gemini.
echo ""
echo "[links] Atualizando links de skills do Antigravity/Gemini..."
for ad in "$HOME/.gemini/skills" "$HOME/.gemini/antigravity/skills" "$HOME/.gemini/antigravity-cli/skills"; do
  ensure_skill_entry_links "$ad" "$SKILLS_DIR"
done
echo "    [i] Se instalar mais skills depois (npx skills add), rode /minerva-setup de novo para vincula-las."

echo ""
echo "======================================================="
echo "  🎉 SETUP CONCLUÍDO! Mapa de Endereços Salvos no PC:"
echo "  • Raiz Global Minerva : $MINERVA_HOME"
echo "  • Skills Unificadas   : $MINERVA_HOME/skills"
echo "  • MCPs Globais Base   : $MINERVA_HOME/mcp_config.json"
echo "  • Painel de Agentes   : $MINERVA_HOME/tools/painel-agents (http://localhost:3333)"
echo "  • Kanban Minimalista  : $MINERVA_HOME/tools/kanban-agents (http://localhost:3334)"
echo "  -> Ao abrir um projeto: 1º Selecione a Persona Minerva | 2º Rode /minerva"
echo "======================================================="
