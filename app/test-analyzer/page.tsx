"use client";

// Geliştirme amaçlı test sayfasıdır. Production'da kullanılmayacaktır.

import { useState, type FormEvent } from "react";

export default function TestAnalyzerPage() {
  const [file, setFile] = useState<File | null>(null);
  const [result, setResult] = useState<Record<string, unknown> | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (!file) return;

    setLoading(true);
    setResult(null);
    setError(null);

    const formData = new FormData();
    formData.set("file", file);

    try {
      const res = await fetch("/api/analyze-article", {
        method: "POST",
        body: formData,
      });

      const data = await res.json();

      if (!res.ok) {
        setError(data.error || `Hata: ${res.status}`);
      } else {
        setResult(data as Record<string, unknown>);
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : "İstek başarısız.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <main style={{ maxWidth: 800, margin: "40px auto", padding: "0 16px", fontFamily: "monospace" }}>
      <h1 style={{ fontSize: 20, marginBottom: 16 }}>🧪 Makale Analizör — Test Arayüzü</h1>

      <form onSubmit={handleSubmit}>
        <input
          type="file"
          accept=".pdf,.docx,.txt"
          onChange={(e) => setFile(e.target.files?.[0] ?? null)}
          style={{ marginRight: 8 }}
        />
        <button type="submit" disabled={!file || loading}>
          {loading ? "Analiz ediliyor…" : "Analiz Et"}
        </button>
      </form>

      {loading && <p style={{ marginTop: 16, color: "#666" }}>Yükleniyor…</p>}

      {error && (
        <pre style={{ marginTop: 16, padding: 12, background: "#fee", border: "1px solid #fcc", borderRadius: 4, whiteSpace: "pre-wrap" }}>
          ❌ {error}
        </pre>
      )}

      {result && (
        <pre style={{ marginTop: 16, padding: 12, background: "#f5f5f5", border: "1px solid #ddd", borderRadius: 4, whiteSpace: "pre-wrap", overflow: "auto" }}>
          {JSON.stringify(result, null, 2)}
        </pre>
      )}
    </main>
  );
}
