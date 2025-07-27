// apps/web/src/pages/admin/properties.tsx
import React, { useState } from "react";
import Link from "next/link";

type Property = {
  id: number;
  title: string;
  location: string;
  price: string;
  status: "active" | "pending" | "archived";
  image: string;
  description: string;
};

export default function AdminProperties() {
  const [search, setSearch] = useState("");
  const [filter, setFilter] = useState<"all"|"active"|"pending"|"archived">("all");
  const [properties, setProperties] = useState<Property[]>([
    {
      id: 1,
      title: "شقة فاخرة في التجمع",
      location: "التجمع الخامس",
      price: "3,200,000",
      status: "active",
      image: "/images/sample1.jpg",
      description: "٣ غرف، ٢ حمام"
    },
    {
      id: 2,
      title: "فيلا فاخرة في زايد",
      location: "الشيخ زايد",
      price: "8,500,000",
      status: "pending",
      image: "/images/sample2.jpg",
      description: "٥ غرف، جاردن"
    },
  ]);

  // بحث وفلترة محلية - اربطيهم بالAPI عند الجاهزية
  const filtered = properties.filter((prop) =>
    (filter === "all" || prop.status === filter) &&
    (search === "" || prop.title.includes(search) || prop.location.includes(search))
  );

  const handleDelete = (id: number) => {
    setProperties(properties.filter((p) => p.id !== id));
  };

  return (
    <div className="py-10 px-4 max-w-7xl mx-auto">
      <div className="flex flex-col md:flex-row md:items-center gap-4 mb-8">
        <input
          type="text"
          placeholder="بحث باسم العقار أو المنطقة"
          className="p-3 rounded-lg border border-gray-200 flex-1"
          value={search}
          onChange={e => setSearch(e.target.value)}
        />
        <select className="p-3 rounded-lg border border-gray-200" value={filter} onChange={e => setFilter(e.target.value as any)}>
          <option value="all">الكل</option>
          <option value="active">نشط</option>
          <option value="pending">قيد الانتظار</option>
          <option value="archived">مؤرشف</option>
        </select>
        <Link href="/admin/add-property" className="bg-blue-700 text-white px-6 py-3 rounded-xl shadow-md">إضافة عقار جديد</Link>
      </div>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
        {filtered.map((property) => (
          <div key={property.id} className="bg-white p-5 rounded-xl shadow-md relative">
            <img src={property.image} alt={property.title} className="w-full h-40 object-cover rounded-xl mb-3" />
            <h3 className="text-lg font-semibold">{property.title}</h3>
            <div className="text-gray-600">{property.location}</div>
            <div className="text-green-600 font-bold">{property.price} جنيه</div>
            <div className="text-sm text-gray-500 mb-2">{property.status === "active" ? "نشط" : property.status === "pending" ? "قيد الانتظار" : "مؤرشف"}</div>
            <p className="text-sm text-gray-700">{property.description}</p>
            <div className="mt-2 flex gap-4">
              <Link href={`/admin/edit-property/${property.id}`} className="text-blue-700 hover:underline">تعديل</Link>
              <button onClick={() => handleDelete(property.id)} className="text-red-700 hover:underline">حذف</button>
            </div>
          </div>
        ))}
      </div>
      {filtered.length === 0 && (
        <div className="text-center text-gray-400 mt-8">لا يوجد عقارات حسب البحث/الفلترة.</div>
      )}
    </div>
  );
}
import React, { useState } from "react";
import api from "@/utils/api";
import toast, { Toaster } from "react-hot-toast";

export default function AddProperty() {
  const [title, setTitle] = useState("");
  const [image, setImage] = useState<File | null>(null);

  const handleSubmit = async (e: any) => {
    e.preventDefault();
    let imageUrl = "";

    if (image) {
      const formData = new FormData();
      formData.append("image", image);
      // Endpoint فعلي من الباك اند بتاعك لرفع الصور
      const res = await api.post("/upload-image", formData, {
        headers: { "Content-Type": "multipart/form-data" },
      });
      imageUrl = res.data.url;
    }

    await api.post("/properties", { title, image: imageUrl });
    toast.success("تم إضافة العقار!");
  };

  return (
    <form onSubmit={handleSubmit}>
      <input value={title} onChange={e => setTitle(e.target.value)} placeholder="اسم العقار" />
      <input type="file" onChange={e => setImage(e.target.files?.[0] ?? null)} />
      <button type="submit">إضافة</button>
      <Toaster />
    </form>
  );
}
