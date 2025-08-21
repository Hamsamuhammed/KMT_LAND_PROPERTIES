import { getJSON } from "@/lib/api";

export default async function PropertiesPage({ searchParams }: { searchParams: any }) {
  const { items, count } = await getJSON<{items:any[],count:number}>("/properties", searchParams).catch(()=>({items:[],count:0}));
  
  return (
    <div className="space-y-4">
      <h1 className="text-xl font-bold">نتائج البحث ({count})</h1>
      <div className="grid gap-2 md:grid-cols-5">
        <input name="q" placeholder="كلمة بحث" defaultValue={searchParams?.q||""} className="border rounded px-3 py-2" form="f"/>
        <input name="type" placeholder="apartment/villa/office/land" defaultValue={searchParams?.type||""} className="border rounded px-3 py-2" form="f"/>
        <input name="status" placeholder="sale/rent" defaultValue={searchParams?.status||""} className="border rounded px-3 py-2" form="f"/>
        <input name="minPrice" placeholder="minPrice" defaultValue={searchParams?.minPrice||""} className="border rounded px-3 py-2" form="f"/>
        <input name="maxPrice" placeholder="maxPrice" defaultValue={searchParams?.maxPrice||""} className="border rounded px-3 py-2" form="f"/>
        <button form="f" className="px-4 py-2 bg-black text-white rounded">فلتر</button>
        <form id="f" method="GET" action="/properties" />
      </div>
      <div className="grid gap-3 md:grid-cols-2">
        {items.map((it:any)=>(
          <div key={it.id} className="border rounded p-3">
            <div className="font-semibold">{it.title}</div>
            <div className="text-sm text-gray-600">{it.location}</div>
            {it.price ? <div className="mt-1">EGP {it.price}</div> : null}
            <a href={`/properties/${it.id}`} className="text-blue-600 text-sm">تفاصيل</a>
          </div>
        ))}
      </div>
    </div>
  );
}