#!/usr/bin/env bash
# Open Intelligence White-Label Overlay für Paperclip (UI-Chrome nur).
# Jede Ersetzung hat einen grep-Vorabcheck: Upstream-Drift bricht den Build sichtbar.
# Ausdrücklich NICHT angefasst: Agent-Prompt-Texte, technische Subsystem-Namen
# ("Paperclip Runner/Sandbox"), Code-Identifikatoren, funktionale Deep-Links
# (Trust-/HTTPS-Doku, Commit-Links).
set -euo pipefail
cd /app

replace() { # replace <datei> <alt> <neu>
  local file="$1" old="$2" new="$3"
  grep -qF -- "$old" "$file" || { echo "OVERLAY-DRIFT: '$old' nicht gefunden in $file" >&2; exit 1; }
  sed -i "s|$old|$new|g" "$file"
}

# ---------------------------------------------------------------- index.html
replace ui/index.html "<title>Paperclip</title>" "<title>Pioneers: Open Intelligence Workforce</title>"
replace ui/index.html 'content="Paperclip"' 'content="Pioneers: Open Intelligence Workforce"'
replace ui/index.html "Paperclip couldn’t start" "Pioneers: Open Intelligence Workforce couldn’t start"

# ---------------------------------------------------------------- Auth / Login
replace ui/src/pages/Auth.tsx "Sign in to Paperclip" "Sign in to Pioneers: Open Intelligence Workforce"
replace ui/src/pages/Auth.tsx "Create your Paperclip account" "Create your Pioneers: Open Intelligence Workforce account"

# ---------------------------------------------------------------- Erststart (Bootstrap)
replace ui/src/components/BootstrapPendingPage.tsx "Check your Paperclip startup logs" "Check your Pioneers: Open Intelligence Workforce startup logs"
replace ui/src/components/BootstrapPendingPage.tsx "the host that runs Paperclip to print" "the host that runs Pioneers: Open Intelligence Workforce to print"
replace ui/src/components/BootstrapPendingPage.tsx "This Paperclip is waiting on its first admin" "This Pioneers: Open Intelligence Workforce is waiting on its first admin"
replace ui/src/components/BootstrapPendingPage.tsx "Finish setting up this Paperclip" "Finish setting up this Pioneers: Open Intelligence Workforce"
replace ui/src/components/BootstrapPendingPage.tsx "create your Paperclip account to become the first" "create your Pioneers: Open Intelligence Workforce account to become the first"

# ---------------------------------------------------------------- Dashboard
replace ui/src/pages/Dashboard.tsx "Welcome to Paperclip. Set up your first organization and agent to get started." "Welcome to Pioneers: Open Intelligence Workforce. Set up your first organization and agent to get started."

# ---------------------------------------------------------------- Einladungen
replace ui/src/pages/InviteLanding.tsx "existing Paperclip account" "existing Pioneers: Open Intelligence Workforce account"
replace ui/src/pages/InviteLanding.tsx "this Paperclip company" "this company"
replace ui/src/pages/InviteLanding.tsx "invited to join Paperclip" "invited to join Pioneers: Open Intelligence Workforce"
replace ui/src/pages/InviteLanding.tsx '"Set up Paperclip"' '"Set up Pioneers: Open Intelligence Workforce"'
replace ui/src/pages/InviteLanding.tsx "Create your Paperclip account first" "Create your Pioneers: Open Intelligence Workforce account first"
replace ui/src/pages/InviteLanding.tsx '"Paperclip board"' '"Pioneers: Open Intelligence Workforce"'
replace ui/src/pages/InviteLanding.tsx "Start with a Paperclip account" "Start with a Pioneers: Open Intelligence Workforce account"
replace ui/src/pages/InviteLanding.tsx "Use the Paperclip account that already matches" "Use the Pioneers: Open Intelligence Workforce account that already matches"
replace ui/src/pages/InviteLanding.tsx "lands on the right Paperclip user" "lands on the right user"
replace ui/src/pages/InviteLanding.tsx "finish setting up Paperclip" "finish setting up Pioneers: Open Intelligence Workforce"

# ---------------------------------------------------------------- Weitere Sichtflächen
replace ui/src/components/CloudSignIn.tsx "Sign in to Paperclip Cloud" "Sign in to Pioneers: Open Intelligence Workforce"
replace ui/src/pages/InviteUxLab.tsx "Sign in to Paperclip" "Sign in to Pioneers: Open Intelligence Workforce"
replace ui/src/pages/InviteUxLab.tsx "Create your Paperclip account" "Create your Pioneers: Open Intelligence Workforce account"
replace ui/src/pages/apps/chat/SlackIdentityStep.tsx "Sign in to Paperclip to link your Slack account" "Sign in to Pioneers: Open Intelligence Workforce to link your Slack account"
replace ui/src/components/AnalyticsConsentBanner.tsx "Paperclip uses analytics and session recordings to improve the product." "Pioneers: Open Intelligence Workforce uses analytics and session recordings to improve the product."
replace ui/src/components/new-agent/ExternalAgentInviteContent.tsx "Paired with Paperclip" "Paired with Pioneers: Open Intelligence Workforce"
replace ui/src/components/new-agent/ExternalAgentInviteContent.tsx "Paperclip authorized the scoped Muse agent connection." "Pioneers: Open Intelligence Workforce authorized the scoped Muse agent connection."
replace ui/src/components/task-chat/tool-taxonomy.ts '"paperclip_read", "Paperclip read", "Paperclip reads"' '"paperclip_read", "Workforce read", "Workforce reads"'
replace ui/src/features/connections/AwsRoleSetup.tsx "This Paperclip instance's address includes a port" "This Pioneers: Open Intelligence Workforce instance's address includes a port"
replace ui/src/features/connections/MachineSignInSetup.tsx "shows for the Paperclip client." "shows for the Pioneers: Open Intelligence Workforce client."
replace ui/src/pages/apps/app-detail/PermissionsPanel.tsx "Paperclip classified this action as" "Pioneers: Open Intelligence Workforce classified this action as"
replace ui/src/components/CloudAccessGate.tsx "this Paperclip instance." "this Pioneers: Open Intelligence Workforce instance."
replace ui/src/features/connections/ConnectionSetupFlow.tsx "Register Paperclip's callback URI in" "Register the Pioneers: Open Intelligence Workforce callback URI in"
replace ui/src/pages/InstanceGeneralSettings.tsx "Sign out of this Paperclip instance." "Sign out of this Pioneers: Open Intelligence Workforce instance."
replace ui/src/pages/apps/chat/ChatEndpointSetup.tsx "Configure a public HTTPS URL for this Paperclip instance before" "Configure a public HTTPS URL for this Pioneers: Open Intelligence Workforce instance before"

# ---------------------------------------------------------------- Fehler & Consent
replace ui/src/components/AppErrorBoundary.tsx "Reloading Paperclip…" "Reloading Pioneers: Open Intelligence Workforce…"
replace ui/src/components/AppErrorBoundary.tsx "Paperclip hit an error" "Pioneers: Open Intelligence Workforce hit an error"
replace ui/src/components/AnalyticsConsentBanner.tsx "Paperclip uses analytics to improve the product." "Pioneers: Open Intelligence Workforce uses analytics to improve the product."

# ---------------------------------------------------------------- Vendor-Links → OI-Repo
replace ui/src/components/SidebarAccountMenu.production.tsx 'const DOCS_URL = "https://docs.paperclip.ing/";' 'const DOCS_URL = "https://github.com/aipioneers/intelligence-platform";'
replace ui/src/components/SidebarAccountMenu.tsx 'const DOCS_URL = "https://docs.paperclip.ing/";' 'const DOCS_URL = "https://github.com/aipioneers/intelligence-platform";'
replace ui/src/components/GitHubStarPrompt.tsx 'export const PAPERCLIP_GITHUB_URL = "https://github.com/paperclipai/paperclip";' 'export const PAPERCLIP_GITHUB_URL = "https://github.com/aipioneers/intelligence-platform";'

# Star-Prompt deaktivieren (Vendor-Verhalten, kein Produktfeature)
if grep -qF '<GitHubStarPrompt />' ui/src/components/BoardDialogs.tsx; then
  sed -i 's|<GitHubStarPrompt />|{/* white-label: star prompt entfernt */}|' ui/src/components/BoardDialogs.tsx
  sed -i '\|import { GitHubStarPrompt } from "./GitHubStarPrompt";|d' ui/src/components/BoardDialogs.tsx
else
  echo "OVERLAY-DRIFT: <GitHubStarPrompt /> nicht gefunden in BoardDialogs.tsx" >&2; exit 1
fi

# ---------------------------------------------------------------- Rust-Toolchain-Pin entfernen
# rust-toolchain.toml pinnt channel="1.97.1" + components=["rustfmt"] — das zwingt
# rustup bei jedem Build zu einem Network-Download (static.rust-lang.org). Der
# installierte stable-Toolchain ist versionstechnisch identisch; ohne Pin läuft
# cargo vollständig offline.
if [ -f packages/paperclip-runner/rust-toolchain.toml ]; then
  grep -qF 'channel = "1.97.1"' packages/paperclip-runner/rust-toolchain.toml \
    || { echo "OVERLAY-DRIFT: rust-toolchain.toml Pin erwartet" >&2; exit 1; }
  rm packages/paperclip-runner/rust-toolchain.toml
fi

# ---------------------------------------------------------------- Webmanifest
replace ui/public/site.webmanifest '"name": "Paperclip",' '"name": "Pioneers: Open Intelligence Workforce",'
replace ui/public/site.webmanifest '"short_name": "Paperclip",' '"short_name": "OI Workforce",'
replace ui/public/site.webmanifest '"description": "AI-powered project management and agent coordination platform",' '"description": "Agenten-Steuerzentrale von Pioneers: Open Intelligence",'
replace ui/public/site.webmanifest '"theme_color": "#18181b",' '"theme_color": "#FFFFFF",'
replace ui/public/site.webmanifest '"background_color": "#18181b",' '"background_color": "#FFFFFF",'

# ---------------------------------------------------------------- Lockup-Komponente (ganze Datei)
grep -qF 'PAPERCLIP_MARK_PATH' ui/src/components/PaperclipLockup.tsx || { echo "OVERLAY-DRIFT: PAPERCLIP_MARK_PATH fehlt" >&2; exit 1; }
cat > ui/src/components/PaperclipLockup.tsx <<'LOCKUP_EOF'
import type { SVGProps } from "react";

interface PaperclipLockupProps extends Omit<SVGProps<SVGSVGElement>, "children"> {
  decorative?: boolean;
  title?: string;
}

const OI_FONT_STACK = "-apple-system, BlinkMacSystemFont, 'Helvetica Neue', Arial, sans-serif";

/**
 * Open Intelligence lockup — wordmark as SVG text so it follows currentColor
 * like the original brand asset did. Size it with a height class (`h-5 w-auto`);
 * width follows the aspect.
 */
export function PaperclipLockup({
  decorative = false,
  title = "Pioneers: Open Intelligence Workforce",
  className,
  ...rest
}: PaperclipLockupProps) {
  return (
    <svg
      {...rest}
      className={className}
      viewBox="0 0 420 40"
      fill="currentColor"
      role={decorative ? undefined : "img"}
      aria-hidden={decorative ? true : undefined}
      aria-label={decorative ? undefined : title}
      focusable="false"
    >
      <text x="0" y="29" fontFamily={OI_FONT_STACK} fontSize="28" fontWeight="600" letterSpacing="-0.56">
        Pioneers: Open Intelligence
      </text>
    </svg>
  );
}

/** The mark alone: OI monogram, theme-adaptive via currentColor. */
export function PaperclipMark({
  decorative = false,
  title = "Pioneers: Open Intelligence Workforce",
  className,
  ...rest
}: PaperclipLockupProps) {
  return (
    <svg
      {...rest}
      className={className}
      viewBox="0 0 32 32"
      fill="none"
      role={decorative ? undefined : "img"}
      aria-hidden={decorative ? true : undefined}
      aria-label={decorative ? undefined : title}
      focusable="false"
    >
      <rect x="1" y="1" width="30" height="30" rx="7" stroke="currentColor" strokeWidth="2" />
      <text x="16" y="21.5" fontFamily={OI_FONT_STACK} fontSize="14" fontWeight="700" letterSpacing="-0.28" fill="currentColor" textAnchor="middle">
        OI
      </text>
    </svg>
  );
}
LOCKUP_EOF

# ---------------------------------------------------------------- Globaler Prose-Pass
# Ersetzt das Standalone-Wort "Paperclip" NUR in String-Literalen (.ts/.tsx) bzw.
# zeilenweise mit funktionellen Ausschluecken (.html/.json/.webmanifest).
# Code-Positionen (Importe wie `import { Paperclip } from "lucide-react"`,
# JSX-Komponenten, Identifikatoren) bleiben unberuehrt. Zeilenausschluesse:
# Header-Namen (X-Paperclip-*), Protokoll-Marker ("application notification"),
# Vendor-/Subsystem-Namen (Paperclip Cloud/Runner/Sandbox/Notebook/Dot), URLs.
node <<'GLOBAL_EOF'
const fs = require("fs"), path = require("path");
const REPLACEMENT = "Pioneers: Open Intelligence Workforce";
const WORD = "Paperclip";
const isIdentChar = (ch) => /[A-Za-z0-9_$]/.test(ch || "");

// Ersetzt \bPaperclip\b NUR innerhalb von String-Literalen (", ', `) —
// dateibreit, damit Multi-Line-Template-Literals funktionieren. Code-,
// Kommentar- und ${}-Ausdrucks-Positionen bleiben unberuehrt.
function replaceInStrings(src) {
  let out = "";
  let i = 0;
  const n = src.length;
  let mode = "code";     // code | expr | dq | sq | tq | lc (line comment) | bc (block comment)
  let ret = "code";      // Zielmodus nach String-/Expr-/Kommentar-Ende
  let braces = 0;
  const tryReplace = () => {
    if (src[i] !== "P" || src.slice(i, i + WORD.length) !== WORD) return false;
    const prevCh = out[out.length - 1] || "";
    if (isIdentChar(prevCh) || isIdentChar(src[i + WORD.length])) return false;
    if (prevCh === "<" || prevCh === "/") return false; // JSX-Tag-Position (<Paperclip, </Paperclip>)
    if (out.endsWith("X-")) return false; // X-Paperclip-* Header-Namen
    const after = src.slice(i + WORD.length, i + WORD.length + 40);
    if (/^\s*(Cloud|Runner|Sandbox|Notebook|Dot)\b/.test(after)) return false; // Vendor-/Subsystem-Namen
    if (/^\s*application notification/.test(after)) return false; // Protokoll-Marker
    out += REPLACEMENT; i += WORD.length; return true;
  };
  while (i < n) {
    const c = src[i], d = src[i + 1];
    if (mode === "lc") {
      if (c === "\n") { mode = ret; ret = "code"; }
      out += c; i++; continue;
    }
    if (mode === "bc") {
      if (c === "*" && d === "/") { mode = ret; ret = "code"; out += "*/"; i += 2; continue; }
      out += c; i++; continue;
    }
    if (mode === "code" || mode === "expr") {
      if (c === "/" && d === "/") { ret = mode; mode = "lc"; out += "//"; i += 2; continue; }
      if (c === "/" && d === "*") { ret = mode; mode = "bc"; out += "/*"; i += 2; continue; }
      if (c === '"' || c === "'") { ret = mode; mode = c === '"' ? "dq" : "sq"; out += c; i++; continue; }
      if (c === "`") { ret = mode; mode = "tq"; out += c; i++; continue; }
      if (mode === "expr") {
        if (c === "{") braces++;
        else if (c === "}") { braces--; if (braces === 0) mode = "tq"; }
      }
      out += c; i++; continue;
    }
    if (mode === "tq") {
      if (c === "\\" && i + 1 < n) { out += src.slice(i, i + 2); i += 2; continue; }
      if (c === "$" && d === "{") { mode = "expr"; braces = 1; out += "${"; i += 2; continue; }
      if (c === "`") { mode = ret; ret = "code"; out += c; i++; continue; }
      if (tryReplace()) continue;
      out += c; i++; continue;
    }
    // dq / sq
    if (c === "\\" && i + 1 < n) { out += src.slice(i, i + 2); i += 2; continue; }
    if (c === (mode === "dq" ? '"' : "'")) { mode = ret; ret = "code"; out += c; i++; continue; }
    if (c === "\n" && (mode === "dq" || mode === "sq")) {
      // doppelte/einfache Strings duerfen nicht ueber Zeilen laufen —
      // hier ist der Parser aus dem Takt (z. B. Regex mit Quote); zuruecksetzen
      mode = "code"; ret = "code";
    }
    if (tryReplace()) continue;
    out += c; i++; continue;
  }
  return out;
}

// JSX-Textknoten: reine Text-Segmente zwischen > und < (ohne Ausdruecke).
function replaceInJsxText(line) {
  return line.replace(/>([^<{}$`]*)</g, (m, inner) => {
    if (!new RegExp("\\b" + WORD + "\\b").test(inner)) return m;
    return ">" + inner.replace(new RegExp("(?<![A-Za-z0-9_$])" + WORD + "(?![A-Za-z0-9_$])", "g"), REPLACEMENT) + "<";
  });
}

function walk(dir, out = []) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    if (e.name === "node_modules" || e.name.startsWith(".") || e.name === "dist") continue;
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p, out);
    else if (/\.(tsx|ts|html|webmanifest|json)$/.test(e.name) && !/\.test\./.test(e.name) && !p.includes("__tests__")) out.push(p);
  }
  return out;
}
// Parse-Validierung: ein aus dem Takt gelaufener Parser darf den Build NIE
// brechen — im Zweifel bleibt die Datei im Zustand vor dem Global-Pass.
// FAIL-CLOSED: ohne esbuild läuft der Global-Pass gar nicht (Root Cause
// 8760-Module-Fehler 2026-11-30: fehlender Parser ließ eine JSX-Korruption
// in AgentDetail.tsx still in den Build). Im Dockerfile muss das Overlay
// daher NACH pnpm install laufen.
const { execFileSync } = require("child_process");
function findEsbuild() {
  for (const c of ["/app/ui/node_modules/.bin/esbuild", "/app/node_modules/.bin/esbuild"]) {
    if (fs.existsSync(c)) return c;
  }
  try {
    const dirs = fs.readdirSync("/app/node_modules/.pnpm").filter((d) => d.startsWith("esbuild@")).sort();
    for (let i = dirs.length - 1; i >= 0; i--) {
      const p = `/app/node_modules/.pnpm/${dirs[i]}/node_modules/esbuild/bin/esbuild`;
      if (fs.existsSync(p)) return p;
    }
  } catch (e) { /* kein pnpm-Store */ }
  return null;
}
const ESBUILD = findEsbuild();
if (!ESBUILD) {
  console.error("OVERLAY-FATAL: esbuild nicht gefunden — Global-Pass ohne Parse-Schutz läuft nicht (fail-closed).");
  console.error("Ursache i.d.R.: Overlay wurde vor 'pnpm install' ausgeführt. Dockerfile-Reihenfolge prüfen.");
  process.exit(1);
}
function parsesOk(file, content) {
  const tmp = "/tmp/overlay-parse-check" + (file.endsWith(".tsx") ? ".tsx" : ".ts");
  fs.writeFileSync(tmp, content);
  try {
    execFileSync(ESBUILD, [tmp, "--outfile=/dev/null"], { stdio: "pipe" });
    return true;
  } catch (e) { return false; }
  finally { try { fs.unlinkSync(tmp); } catch (e2) { /* egal */ } }
}

// Scope: UI-Quellen + Workspace-Pakete + Server (beides wird ins UI-Bundle
// eingebracht: Connector-/App-Definitionen, Fallback-Namen, Attribution).
// dist/ wird übersprungen — Stage 3 baut sie aus den gebrandeten Quellen neu.
// AUSNAHME packages/paperclip-runner: Integritäts-Gates (Capability-Inventory,
// PRP-Protocol-Manifest) vergleichen generierte Artefakte mit den Quellen —
// gebrandete Runner-Strings brechen den Build ("stale expectedSemantics").
// Runner-Strings sind Protokoll-/Tool-Katalog-/Log-Inhalte (Guard-Kategorie).
// AUSNAHME packages/mcp-server: Das Capability-Inventory-Check liest die
// MCP-Tool-Beschreibungen (paperclipMe/paperclipApiRequest) LIVE aus
// tools.ts; der Generator braucht ein externes Eval-Korpus
// (PAPERCLIP_EVALS_ROOT) und ist im Build nicht ausführbar. Tool-Namen sind
// ohnehin Protokoll-Identifikatoren — Beschreibungen gehören dazu.
const files = walk("/app/ui/src")
  .concat(walk("/app/packages").filter((p) => !p.includes("/paperclip-runner/") && !p.includes("/mcp-server/")))
  .concat(walk("/app/server/src"))
  .concat(["/app/ui/index.html", "/app/ui/public/site.webmanifest"]);
let changedFiles = 0, revertedFiles = 0;
for (const f of files) {
  const isCode = /\.(tsx|ts)$/.test(f);
  const before = fs.readFileSync(f, "utf8");
  if (!/\bPaperclip\b/.test(before)) continue;
  let next = isCode ? replaceInStrings(before) : before.replace(/\bPaperclip\b/g, REPLACEMENT);
  if (isCode) {
    // JSX-Textknoten: reine Text-Segmente zwischen > und < (mehrzeilig!
    // Der Charakter-Klasse ist \n erlaubt — nur split("\n") war der alte
    // Blocker; Segmente mit {}, $, ` bleiben aussen vor).
    next = next.replace(/>([^<{}$`]*)</g, (m, inner) => {
      if (!/\bPaperclip\b/.test(inner)) return m;
      return ">" + inner.replace(/(?<![A-Za-z0-9_$])Paperclip(?![A-Za-z0-9_$])/g, REPLACEMENT) + "<";
    });
  }
  if (next !== before) {
    // JSX-Tag-Korruption erkennen (esbuild akzeptiert kaputte Tag-Namen!)
    const jsxTagCorrupt = /<\s*Pioneers: Open Intelligence Workforce\b/.test(next) && !/<\s*Pioneers: Open Intelligence Workforce\b/.test(before);
    if (isCode && (!parsesOk(f, next) || jsxTagCorrupt)) {
      fs.writeFileSync(f, before);
      revertedFiles++;
      console.log(`GLOBAL-PASS REVERT (${jsxTagCorrupt ? "jsx-tag" : "parse"}): ${f}`);
      continue;
    }
    fs.writeFileSync(f, next);
    changedFiles++;
  }
}
console.log(`GLOBAL-PASS: ${changedFiles} Dateien geaendert, ${revertedFiles} zurueckgesetzt (Parse-Schutz)`);
GLOBAL_EOF

echo "OVERLAY-OK: alle Ersetzungen angewendet"
