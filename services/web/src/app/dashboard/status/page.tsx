"use client";
import { useEffect, useMemo, useState } from "react";

function Btn({ label, onClick }: { label: string; onClick: () => void }) {
  return (
    <button
      style={{
        margin: 6,
        padding: "10px 14px",
        border: "1px solid #ddd",
        borderRadius: 8,
        cursor: "pointer",
      }}
      onClick={onClick}
    >
      {label}
    </button>
  );
}

function mark(t: string, q: string) {
  if (!q) return t;
  try {
    const re = new RegExp(q.replace(/[.*+?^${}()|[\]\\]/g, "\\\\$&"), "gi");
    return t.replace(re, (m) => `__H__${m}__E__`);
  } catch {
    return t;
  }
}

export default function Page() {
  const [out, setOut] = useState("");
  const [mode, setMode] = useState<"text" | "json" | "live">("text");
  const [json, setJson] = useState<any>(null);
  const [q, setQ] = useState("");
  const [runMsg, setRunMsg] = useState("");

  async function loadText() {
    setMode("text");
    setOut("⏳...");
    const r = await fetch("/api/status", { cache: "no-store" });
    setOut(await r.text());
  }

  async function loadJSON() {
    setMode("json");
    const r = await fetch("/api/status/json", { cache: "no-store" });
    setJson(await r.json());
  }

  async function openLog() {
    setMode("text");
    const r = await fetch("/api/logs/last-run", { cache: "no-store" });
    setOut(await r.text());
  }

  function downloadLog() {
    window.location.href = "/api/logs/last-run/download";
  }

  function downloadJSON() {
    window.location.href = "/api/status/json/download";
  }

  async function runAll() {
    setRunMsg("⏳...");
    const token = localStorage.getItem("RUN_ALL_TOKEN") || "";
    const r = await fetch("/api/actions/run-all", {
      method: "POST",
      headers: { Authorization: `Bearer ${token}` },
    });
    setRunMsg((await r.json()).ok ? "✅ started" : "❌ fail");
  }

  async function fixPerms() {
    await fetch("/api/admin/fix-perms", { method: "POST" });
    alert("✅ Permissions fixed");
  }

  async function clearCache() {
    await fetch("/api/admin/clear-cache", { method: "POST" });
    alert("✅ Cache cleared");
  }

  // 🆕 Tail live logs
  async function tailLogs() {
    setMode("live");
    setOut("");
    const res = await fetch("/api/logs/live");
    if (!res.body) return;
    const reader = res.body.getReader();
    const decoder = new TextDecoder();
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      setOut((p) => p + decoder.decode(value));
    }
  }

  const highlighted = useMemo(
    () =>
      !out
        ? ""
        : mark(out, q).replace(/__H__/g, "<mark>").replace(/__E__/g, "</mark>"),
    [out, q]
  );

  useEffect(() => {
    loadText();
  }, []);

  return (
    <div style={{ padding: 20 }}>
      <h1>📊 Aqario Status Dashboard</h1>
      <div style={{ display: "flex", flexWrap: "wrap" }}>
        <Btn label="Status Text" onClick={loadText} />
        <Btn label="Status JSON" onClick={loadJSON} />
        <Btn label="Open Last Log" onClick={openLog} />
        <Btn label="Download Last Log" onClick={downloadLog} />
        <Btn label="Download status.json" onClick={downloadJSON} />
        <Btn label="Run ALL Now" onClick={runAll} />
        <Btn label="Fix Permissions" onClick={fixPerms} />
        <Btn label="Clear Cache" onClick={clearCache} />
        <Btn label="Tail Live Logs" onClick={tailLogs} />
        <input
          placeholder="بحث..."
          value={q}
          onChange={(e) => setQ(e.target.value)}
          style={{ margin: 6, padding: "8px" }}
        />
        <input
          placeholder="RUN_ALL_TOKEN (مرة)"
          onChange={(e) => localStorage.setItem("RUN_ALL_TOKEN", e.target.value)}
          style={{ margin: 6, padding: "8px" }}
        />
      </div>
      {mode === "json" ? (
        <pre>{JSON.stringify(json, null, 2)}</pre>
      ) : (
        <pre
          style={{ whiteSpace: "pre-wrap" }}
          dangerouslySetInnerHTML={{ __html: highlighted }}
        />
      )}
      {runMsg && <p>{runMsg}</p>}
    </div>
  );
}
