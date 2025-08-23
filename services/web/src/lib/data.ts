export async function fetchProperties(){
  const r = await fetch("/api/properties");
  if(!r.ok) return [];
  return r.json();
}
