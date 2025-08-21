import Card from "@/components/ui/Card";
import Badge from "@/components/ui/Badge";
import { getJSON } from "@/lib/api";

export default async function Home() {
  const { items } = await getJSON<{items:any[]}>("/properties").catch(()=>({items:[]}));
  
  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-bold">اكتشف أحدث العقارات</h1>
      <div className="grid gap-3 md:grid-cols-2">
        {items.map((it:any)=>(
          <Card key={it.id}>
            <div className="flex items-start justify-between">
              <div>
                <h3 className="font-bold">{it.title}</h3>
                <p className="text-sm text-gray-600">{it.location || "-"}</p>
                {it.price ? <p className="mt-1"><Badge>EGP {it.price}</Badge></p> : null}
              </div>
              <a href={`/properties/${it.id}`} className="text-blue-600 text-sm">تفاصيل</a>
            </div>
          </Card>
        ))}
      </div>
    </div>
  );
}