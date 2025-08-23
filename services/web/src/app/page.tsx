"use client";
import { useEffect, useState } from "react";

export default function Home() {
  const [health, setHealth] = useState("Checking…");
  useEffect(() => {
    fetch("/api/health").then(r => r.ok ? r.json() : Promise.reject()).then(_ => setHealth("OK ✅")).catch(_ => setHealth("Down ❌"));
  }, []);
  return (
    <main className="container">
      <h1 className="h1">Welcome to Aqario 🌍</h1>
      <p style={{maxWidth:680, lineHeight:1.6}}>Your AI-powered hub for smarter real estate. Explore properties and close deals faster.</p>
      <div style={{marginTop:16, marginBottom:12}}>
        <a className="btn" href="#">🚀 Explore Now</a>
      </div>
      <span className="badge">API health: {health}</span>
    </main>
  );
}
