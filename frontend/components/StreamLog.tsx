"use client";

import { useEffect, useRef } from "react";
import { cn } from "@/lib/utils";

export interface LogEntry {
  timestamp: string;
  type: "status" | "progress";
  message: string;
}

interface StreamLogProps {
  /** Log entries to display, in chronological order. */
  entries: LogEntry[];
}

const TYPE_STYLES: Record<LogEntry["type"], string> = {
  status: "text-primary font-medium",
  progress: "text-muted-foreground",
};

const TYPE_PREFIX: Record<LogEntry["type"], string> = {
  status: "›",
  progress: "·",
};

/**
 * StreamLog — scrollable live event log shown while a query runs.
 *
 * Auto-scrolls to the latest entry as new events arrive.
 */
export default function StreamLog({ entries }: StreamLogProps) {
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [entries]);

  if (entries.length === 0) return null;

  return (
    <div
      className={cn(
        "w-full rounded-lg border border-border bg-card p-4",
        "max-h-52 overflow-y-auto font-mono text-xs leading-relaxed"
      )}
      aria-label="Query progress log"
      aria-live="polite"
    >
      {entries.map((entry, idx) => (
        <div key={idx} className="flex gap-2 py-0.5">
          <span className="shrink-0 text-muted-foreground">{entry.timestamp}</span>
          <span className={cn("shrink-0", TYPE_STYLES[entry.type])}>
            {TYPE_PREFIX[entry.type]}
          </span>
          <span className={TYPE_STYLES[entry.type]}>{entry.message}</span>
        </div>
      ))}
      <div ref={bottomRef} />
    </div>
  );
}
