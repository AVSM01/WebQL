"use client";

import { useCallback, useRef, useState } from "react";
import QueryInput from "@/components/QueryInput";
import StreamLog, { type LogEntry } from "@/components/StreamLog";
import ResultsTable from "@/components/ResultsTable";
import ErrorCard from "@/components/ErrorCard";
import { streamQuery } from "@/lib/stream-client";

// ── State machine types ───────────────────────────────────────────────────────

type AppState = "IDLE" | "RUNNING" | "DONE" | "ERROR";

interface ResultData {
  rows: Record<string, string>[];
  columns: string[];
}

// ── Helpers ───────────────────────────────────────────────────────────────────

function getTimestamp(): string {
  return new Date().toLocaleTimeString("en-GB", {
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
  });
}

// ── Page ─────────────────────────────────────────────────────────────────────

export default function Home() {
  const [appState, setAppState] = useState<AppState>("IDLE");
  const [log, setLog] = useState<LogEntry[]>([]);
  const [result, setResult] = useState<ResultData | null>(null);
  const [errorMessage, setErrorMessage] = useState<string>("");

  // Keep a ref to the abort function so we can cancel mid-stream
  const abortRef = useRef<(() => void) | null>(null);

  const handleSubmit = useCallback((query: string) => {
    // Reset previous state
    setLog([]);
    setResult(null);
    setErrorMessage("");
    setAppState("RUNNING");

    const abort = streamQuery(
      query,
      (event) => {
        if (event.type === "status" || event.type === "progress") {
          setLog((prev) => [
            ...prev,
            {
              timestamp: getTimestamp(),
              type: event.type as "status" | "progress",
              message: event.message,
            },
          ]);
        } else if (event.type === "complete") {
          setResult(event.result);
          setAppState("DONE");
        } else if (event.type === "error") {
          setErrorMessage(event.message);
          setAppState("ERROR");
        }
      },
      () => {
        // onDone: guard against stream ending without a terminal event
        setAppState((prev) => (prev === "RUNNING" ? "ERROR" : prev));
      }
    );

    abortRef.current = abort;
  }, []);

  return (
    <main className="min-h-screen bg-background flex flex-col items-center px-4 py-16">
      {/* ── Brand header ──────────────────────────────────────────────────── */}
      <header className="mb-12 flex flex-col items-center gap-3">
        <h1 className="text-5xl font-extrabold tracking-tight text-foreground">
          Web
          <span className="text-primary">QL</span>
        </h1>
        <p className="text-center text-muted-foreground text-sm max-w-sm">
          Query any website like a database using natural language or SQL syntax.
          Powered by AI + browser automation.
        </p>
      </header>

      {/* ── Query input ───────────────────────────────────────────────────── */}
      <section className="w-full max-w-3xl flex flex-col gap-6">
        <QueryInput
          onSubmit={handleSubmit}
          disabled={appState === "RUNNING"}
        />

        {/* ── Live log (shown while RUNNING or after) ──────────────────── */}
        {log.length > 0 && <StreamLog entries={log} />}

        {/* ── Results table (DONE state) ────────────────────────────────── */}
        {appState === "DONE" && result && (
          <ResultsTable columns={result.columns} rows={result.rows} />
        )}

        {/* ── Error card (ERROR state) ──────────────────────────────────── */}
        {appState === "ERROR" && <ErrorCard message={errorMessage} />}
      </section>

      {/* ── Footer ───────────────────────────────────────────────────────── */}
      <footer className="mt-auto pt-16 text-xs text-muted-foreground">
        WebQL — built with Next.js 14 · FastAPI · TinyFish · Fireworks.ai
      </footer>
    </main>
  );
}
