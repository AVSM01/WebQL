// lib/stream-client.ts
// Applies: @webql-frontend, @google-style-guide

export type StreamEvent =
  | { type: "status" | "progress"; message: string }
  | { type: "complete"; result: { rows: Record<string, string>[]; columns: string[] } }
  | { type: "error"; message: string };

export function streamQuery(
  query: string,
  onEvent: (event: StreamEvent) => void,
  onDone: () => void
): () => void {
  const apiBase = process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000";
  const url = `${apiBase}/api/query`;

  // Use fetch SSE (Next.js 14 compatible)
  const controller = new AbortController();

  fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ query }),
    signal: controller.signal,
  })
    .then(async (res) => {
      const reader = res.body!.getReader();
      const decoder = new TextDecoder();
      let buffer = "";

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split("\n\n");
        buffer = lines.pop() ?? "";

        for (const line of lines) {
          const data = line.replace(/^data: /, "").trim();
          if (data) onEvent(JSON.parse(data) as StreamEvent);
        }
      }
      onDone();
    })
    .catch((err) => {
      if (err.name !== "AbortError") {
        onEvent({ type: "error", message: "Connection failed. Please try again." });
        onDone();
      }
    });

  return () => controller.abort();
}
