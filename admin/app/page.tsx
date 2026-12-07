"use client";
// Admin dashboard: content status + the UX self-diagnosis backlog (top fixes by
// frequency*severity). This is the human side of the loop: the app records its own
// UI, the vision-LLM audits it, you see the findings here and act on them.
import { useEffect, useState } from "react";
import type { Course, UxFinding } from "../../lib/content-types";

export default function Dashboard() {
  const [courses, setCourses] = useState<Course[]>([]);
  const [findings, setFindings] = useState<UxFinding[]>([]);

  useEffect(() => {
    fetch("/api/courses").then((r) => r.json()).then(setCourses).catch(() => {});
    fetch("/api/ux-runs").then((r) => r.json().then((r) => r.findings)).then(setFindings).catch(() => {});
  }, []);

  const top = [...findings].sort((a, b) => sev(b) - sev(a)).slice(0, 5);
  const pending = courses.filter((c) => c.status === "review" || c.status === "generating");

  return (
    <main style={{ maxWidth: 1000, margin: "0 auto", padding: 24, fontFamily: "system-ui" }}>
      <h1>Sereno · Content &amp; UX Console</h1>

      <section>
        <h2>Generating / in review</h2>
        {pending.length === 0 ? (
          <p>Nothing in the pipeline.</p>
        ) : (
          <ul>
            {pending.map((c) => (
              <li key={c.id}>
                {c.title.en ?? c.title.es}: <em>{c.status}</em>
                {" "}
                <a href={`/courses/${c.id}`}>open</a>
              </li>
            ))}
          </ul>
        )}
      </section>

      <section>
        <h2>Top UX fixes (auto from app captures)</h2>
        {top.length === 0 ? (
          <p>No UX findings yet. Captures stream in from the app's UX Insights feature.</p>
        ) : (
          <ol>
            {top.map((f) => (
              <li key={f.id}>
                <b style={{ color: f.severity === "high" ? "red" : "orange" }}>[{f.severity}]</b>{" "}
                {f.title} — {f.suggestion}
              </li>
            ))}
          </ol>
        )}
      </section>
    </main>
  );
}

function sev(f: UxFinding) { return f.severity === "high" ? 3 : f.severity === "medium" ? 2 : 1; }
