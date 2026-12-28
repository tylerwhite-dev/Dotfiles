import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { homedir } from "node:os";
import { sep } from "node:path";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

export default function (pi: ExtensionAPI) {
  pi.on("session_start", (_event, ctx) => {
    if (!ctx.hasUI) return;

    ctx.ui.setFooter((_tui, _theme, footerData) => ({
      invalidate() {},
      render(width: number) {
        const model = ctx.model?.id.split("/").pop() ?? "No model";
        const usage = ctx.getContextUsage();
        const limit = usage?.contextWindow ?? ctx.model?.contextWindow;
        const percent = usage?.percent == null ? "—" : `${Math.round(usage.percent)}%`;
        const context = limit ? `${percent} / ${Math.round(limit / 1000)}k` : percent;
        const mode = process.env.PI_PERMISSION_MODE;
        const label = mode ? mode[0].toUpperCase() + mode.slice(1) : undefined;

        const status = footerData.getExtensionStatuses().get("tps") ?? "";
        const speed = status.replace(/\x1b\[[0-?]*[ -/]*[@-~]/g, "")
          .match(/\b\d+(?:\.\d+)?\s+tps\b/)?.[0];
        const left = [model, context, label, speed].filter(Boolean).join("  ·  ");

        const home = homedir();
        const cwd = ctx.cwd;
        const directory = cwd === home ? "~" : cwd.startsWith(home + sep) ? "~" + cwd.slice(home.length) : cwd;
        const right = truncateToWidth(directory, Math.min(visibleWidth(directory), Math.ceil(width / 2)));
        const fittedLeft = truncateToWidth(left, Math.max(0, width - visibleWidth(right) - 2));
        const spacing = " ".repeat(Math.max(0, width - visibleWidth(fittedLeft) - visibleWidth(right)));
        return [fittedLeft + spacing + right];
      },
    }));
  });
}
