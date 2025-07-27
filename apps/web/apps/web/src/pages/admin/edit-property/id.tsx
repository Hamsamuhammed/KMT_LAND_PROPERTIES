// apps/web/src/pages/admin/edit-property/[id].tsx
import React, { useState, useEffect } from "react";
import { useRouter } from "next/router";

export default function EditProperty() {
  const router = useRouter();
  const { id } = router.query;
  // بيانات وهمية للشرح، اربطيها بالـ API عند الجاهزية
  const [data, setData] = useState<any>({ title: "", location: "", price: "", description: "" });

  useEffect(() => {
    // استدعاء بيانات العقار
    setData({ title: "عنوان تجريبي", location: "القاهرة", price: "123456", description: "تفاصيل العقار..." });
  }, [id]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    alert("تم تحديث العقار!");
    router.push("/admin/properties");
  };

  return (
    <div className="py-10 px-4 max-w-3xl mx-auto">
      <h2 className="text-3xl font-bold text-blue-900 mb-6">تعديل بيانات العقار</h2>
      <form className="flex flex-col gap-6" onSubmit={handleSubmit}>
        <input type="text" placeholder="عنوان العقار" className="p-3 rounded-lg border border-gray-200" value={data.title} onChange={e => setData({...data, title: e.target.value})} required />
        <input type="text" placeholder="الموقع" className="p-3 rounded-lg border border-gray-200" value={data.location} onChange={e => setData({...data, location: e.target.value})} required />
        <input type="text" placeholder="السعر" className="p-3 rounded-lg border border-gray-200" value={data.price} onChange={e => setData({...data, price: e.target.value})} required />
        <textarea placeholder="وصف العقار" className="p-3 rounded-lg border border-gray-200" value={data.description} onChange={e => setData({...data, description: e.target.value})} required />
        <button type="submit" className="bg-green-700 text-white py-3 rounded-lg font-semibold">حفظ التعديلات</button>
      </form>
    </div>
  );
}
