import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

interface LMStudioModel {
  id: string;
  state: string;
  loaded_context_length?: number;
}

export default function (pi: ExtensionAPI) {
  pi.on("agent_end", async (_event, ctx) => {
    const model = ctx.model;
    if (!model?.provider.startsWith("local-lmstudio-")) return;

    // LM Studio may finish loading the model only after the first request.
    const url = new URL("/api/v0/models", model.baseUrl);
    const response = await fetch(url, {
      signal: AbortSignal.timeout(2000),
      redirect: "error",
    }).catch(() => undefined);
    if (!response?.ok) return;

    const catalog: { data?: LMStudioModel[] } | undefined = await response.json().catch(() => undefined);
    const loaded = Array.isArray(catalog?.data)
      ? catalog.data.find((entry) => entry?.id === model.id && entry.state === "loaded")
      : undefined;
    const contextWindow = loaded?.loaded_context_length;
    if (typeof contextWindow !== "number" || !Number.isSafeInteger(contextWindow) || contextWindow <= 0) return;

    const active = ctx.model;
    if (active?.provider !== model.provider || active.id !== model.id || active.contextWindow === contextWindow) return;
    await pi.setModel({
      ...active,
      contextWindow,
      maxTokens: Math.min(active.maxTokens, contextWindow),
    });
  });
}
