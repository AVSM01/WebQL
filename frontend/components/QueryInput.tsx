"use client";

import { KeyboardEvent, useRef } from "react";
import { cn } from "@/lib/utils";

interface QueryInputProps {
  /** Called when the user submits a non-empty query string. */
  onSubmit: (query: string) => void;
  /** Disables the textarea and button while a query is running. */
  disabled: boolean;
}

/**
 * QueryInput — textarea with a "Run Query" button.
 *
 * Keyboard shortcut: Cmd/Ctrl + Enter to submit.
 */
export default function QueryInput({ onSubmit, disabled }: QueryInputProps) {
  const textareaRef = useRef<HTMLTextAreaElement>(null);

  function handleSubmit() {
    const value = textareaRef.current?.value.trim() ?? "";
    if (value) onSubmit(value);
  }

  function handleKeyDown(e: KeyboardEvent<HTMLTextAreaElement>) {
    if ((e.metaKey || e.ctrlKey) && e.key === "Enter") {
      e.preventDefault();
      handleSubmit();
    }
  }

  return (
    <div className="flex flex-col gap-3 w-full">
      <textarea
        ref={textareaRef}
        rows={4}
        disabled={disabled}
        onKeyDown={handleKeyDown}
        placeholder={
          `Try: "Show me laptops under ₹60,000 on Flipkart"\n` +
          `Or SQL: "SELECT name, price FROM amazon.in WHERE price < 5000"`
        }
        className={cn(
          "w-full resize-none rounded-lg border border-border bg-card px-4 py-3",
          "text-foreground placeholder:text-muted-foreground",
          "font-mono text-sm leading-relaxed",
          "focus:outline-none focus:ring-2 focus:ring-ring",
          "transition-opacity",
          disabled && "opacity-50 cursor-not-allowed"
        )}
      />
      <div className="flex items-center justify-between">
        <span className="text-xs text-muted-foreground">
          Press{" "}
          <kbd className="rounded border border-border bg-secondary px-1.5 py-0.5 font-mono text-xs">
            ⌘ Enter
          </kbd>{" "}
          to run
        </span>
        <button
          onClick={handleSubmit}
          disabled={disabled}
          className={cn(
            "rounded-lg bg-primary px-5 py-2 text-sm font-semibold text-primary-foreground",
            "hover:bg-primary/90 active:scale-95 transition-all duration-150",
            disabled && "opacity-50 cursor-not-allowed"
          )}
        >
          {disabled ? "Running…" : "Run Query"}
        </button>
      </div>
    </div>
  );
}
