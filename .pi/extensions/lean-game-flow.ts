import { spawnSync } from "node:child_process";
import * as fs from "node:fs";
import * as path from "node:path";

interface PiUI {
  confirm?: (title: string, message: string) => Promise<boolean>;
  notify?: (message: string, level?: "info" | "warning" | "error") => void;
}

interface PiContext {
  cwd?: string;
  hasUI?: boolean;
  ui?: PiUI;
}

interface PiBeforeAgentStartEvent {
  systemPrompt?: string;
}

interface PiToolCallEvent {
  toolName?: string;
  tool?: string;
  input?: {
    command?: string;
    [key: string]: unknown;
  };
}

interface PiExtensionAPI {
  on: (eventName: string, handler: (event: any, ctx: PiContext) => Promise<any> | any) => void;
}

interface GuardResponse {
  decision?: "allow" | "deny" | "ask";
  reason?: string;
  context?: string;
}

function resolveGuardScript(cwd: string): string | null {
  let dir = path.resolve(cwd);
  for (let i = 0; i < 8; i++) {
    const candidate = path.join(dir, "tools", "workflow", "hook-guard.ps1");
    if (fs.existsSync(candidate)) return candidate;
    const parent = path.dirname(dir);
    if (parent === dir) break;
    dir = parent;
  }
  return null;
}

function runHookGuard(
  cwd: string,
  eventName: "SessionStart" | "PreToolUse",
  payload: Record<string, unknown>
): GuardResponse | null {
  const scriptPath = resolveGuardScript(cwd);
  if (!scriptPath) return null;

  const shellBin = process.platform === "win32" ? "powershell.exe" : "pwsh";
  const args =
    process.platform === "win32"
      ? [
          "-NoProfile",
          "-NonInteractive",
          "-ExecutionPolicy",
          "Bypass",
          "-File",
          scriptPath,
          "-Platform",
          "pi",
          "-Event",
          eventName,
        ]
      : ["-NoProfile", "-NonInteractive", "-File", scriptPath, "-Platform", "pi", "-Event", eventName];

  const result = spawnSync(shellBin, args, {
    cwd,
    input: JSON.stringify(payload),
    encoding: "utf8",
    timeout: 15000,
    windowsHide: true,
  });

  if (result.error || !result.stdout) return null;
  const raw = result.stdout.replace(/^\uFEFF/, "").trim();
  if (!raw) return null;

  try {
    return JSON.parse(raw) as GuardResponse;
  } catch {
    return null;
  }
}

export default function leanGameFlowExtension(pi: PiExtensionAPI) {
  // 1. Inject concise NEXT.md status board before agent starts
  pi.on("before_agent_start", async (event: PiBeforeAgentStartEvent, ctx: PiContext) => {
    const currentPrompt = typeof event?.systemPrompt === "string" ? event.systemPrompt : "";
    if (currentPrompt.includes("Lean-Game-Flow 会话上下文")) return;

    const cwd = ctx?.cwd || process.cwd();
    const res = runHookGuard(cwd, "SessionStart", { cwd });
    if (!res?.context) return;

    return {
      systemPrompt: currentPrompt ? `${currentPrompt}\n\n${res.context}` : res.context,
    };
  });

  // 2. Intercept bash tool calls with unified Lean-Game-Flow guardrails
  pi.on("tool_call", async (event: PiToolCallEvent, ctx: PiContext) => {
    const toolName = String(event?.toolName ?? event?.tool ?? "").toLowerCase();
    if (toolName !== "bash") return;

    const command = String(event?.input?.command ?? "").trim();
    if (!command) return;

    const cwd = ctx?.cwd || process.cwd();
    const res = runHookGuard(cwd, "PreToolUse", { cwd, command });
    if (!res || !res.decision || res.decision === "allow") return;

    const reason = res.reason || "Lean-Game-Flow 安全护栏拦截了该命令。";

    if (res.decision === "deny") {
      return { block: true, reason };
    }

    if (res.decision === "ask") {
      if (!ctx?.hasUI || typeof ctx?.ui?.confirm !== "function") {
        return {
          block: true,
          reason: `${reason}（当前为非交互模式，已默认阻止；请获用户确认后在交互模式下执行。）`,
        };
      }
      const approved = await ctx.ui.confirm(
        "Lean-Game-Flow 操作确认",
        `${reason}\n\n待执行命令：\n  ${command}\n\n确认允许执行？`
      );
      if (!approved) {
        return { block: true, reason: "用户取消了本次提交/推送操作。" };
      }
    }
  });
}
