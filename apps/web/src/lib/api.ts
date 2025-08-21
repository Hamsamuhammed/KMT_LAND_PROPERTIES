export const API_BASE = process.env.NEXT_PUBLIC_API_URL || "http://localhost:4000/api";

export async function getJSON<T>(url: string, params?: Record<string, any>): Promise<T> {
  const q = params ? "?" + new URLSearchParams(Object.entries(params).map(([k,v])=>[k,String(v)])).toString() : "";
  const res = await fetch(`${API_BASE}${url}${q}`, { 
    headers: { "content-type":"application/json" }, 
    cache: "no-store" 
  });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json() as Promise<T>;
}