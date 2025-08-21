import { API_BASE, getJSON } from "@/lib/api";

export default async function PropertyDetails({ params }: { params: { id: string } }) {
  const data = await getJSON<any>(`/properties/${params.id}`).catch(()=>null);
  
  if (!data) return <div>لم يتم العثور على العقار.</div>;
  
  return (
    <div className="space-y-3">
      <h1 className="text-2xl font-bold">{data.title}</h1>
      <p className="text-gray-600">{data.location}</p>
      <p>{data.description}</p>
      {data.price ? <p className="font-semibold">EGP {data.price}</p> : null}
      
      <form action={`${API_BASE.replace('/api','')}/api/integrations/lead`} method="post" className="space-y-2 border p-4 rounded">
        <input type="hidden" name="property_id" value={data.id} />
        <input name="name" placeholder="الاسم" className="border p-2 rounded w-full" />
        <input name="phone" placeholder="الهاتف" className="border p-2 rounded w-full" />
        <input name="note" placeholder="ملاحظة" className="border p-2 rounded w-full" />
        <button className="px-4 py-2 bg-black text-white rounded">إرسال Lead</button>
      </form>
    </div>
  );
}