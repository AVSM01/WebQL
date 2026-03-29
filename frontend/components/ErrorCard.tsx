"use client";

import { cn } from "@/lib/utils";

interface ErrorCardProps {
  /** Human-readable error message from the backend or network. */
  message: string;
}

/**
 * ErrorCard — shows a FAILED state with a helpful tip.
 */
export default function ErrorCard({ message }: ErrorCardProps) {
  return (
    <div
      role="alert"
      className={cn(
        "w-full rounded-lg border border-destructive/40 bg-destructive/10 p-5",
        "flex flex-col gap-2"
      )}
    >
      {/* Icon + title row */}
      <div className="flex items-center gap-2">
        <span className="text-destructive text-lg" aria-hidden>
          ✕
        </span>
        <p className="font-semibold text-destructive text-sm">Query Failed</p>
      </div>

      {/* Error message */}
      <p className="text-sm text-foreground/80">{message}</p>

      {/* Tip */}
      <div className="mt-1 rounded-md border border-amber-500/30 bg-amber-500/10 px-3 py-2 text-xs text-amber-400">
        <strong>Tip:</strong> Try being more specific about the website and
        data you want. For example:{" "}
        <em>"Show me laptops under ₹60,000 on Flipkart with ratings above 4"</em>.
      </div>
    </div>
  );
}
