"use client";

import { cn } from "@/lib/utils";

interface ResultsTableProps {
  /** Column names derived from the first result row. */
  columns: string[];
  /** Data rows — each key corresponds to a column name. */
  rows: Record<string, string>[];
}

/**
 * ResultsTable — auto-columns data table using a plain HTML table
 * styled to match the shadcn/ui design system.
 *
 * Shows aN results count badge above the table.
 */
export default function ResultsTable({ columns, rows }: ResultsTableProps) {
  if (rows.length === 0 || columns.length === 0) return null;

  return (
    <div className="flex flex-col gap-3 w-full">
      {/* Result count badge */}
      <p className="text-sm text-muted-foreground">
        <span className="font-semibold text-foreground">{rows.length}</span>{" "}
        {rows.length === 1 ? "result" : "results"} found
      </p>

      {/* Scrollable table wrapper */}
      <div className="w-full overflow-x-auto rounded-lg border border-border">
        <table className="w-full text-sm">
          <thead className="bg-secondary/60">
            <tr>
              {columns.map((col) => (
                <th
                  key={col}
                  className={cn(
                    "px-4 py-3 text-left font-semibold text-foreground",
                    "uppercase tracking-wide text-xs"
                  )}
                >
                  {col}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {rows.map((row, rowIdx) => (
              <tr
                key={rowIdx}
                className={cn(
                  "border-t border-border transition-colors",
                  "hover:bg-secondary/30"
                )}
              >
                {columns.map((col) => (
                  <td
                    key={col}
                    className="px-4 py-3 text-foreground align-top"
                  >
                    {row[col] ?? "—"}
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
