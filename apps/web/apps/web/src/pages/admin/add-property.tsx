// apps/web/src/pages/admin/add-property.tsx
import React, { useState } from "react";
import { useRouter } from "next/router";

export default function AddProperty() {
  const [title, setTitle] = useState("");
  const [location, setLocation] = useState("");
  const [price, setPrice] = useState("");
  const [description, setDescription] = useState("");
  const [image, setImage] = useState<File | null>(null);
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files[0]) setImage(e.target.files[0]);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    // API: رفع صورة وحفظ بيانات
    setTimeout(() => {
      alert("تم إضافة العقار!");
      setLoading(false);
      router.push("/admin/properties");
    }, 1500);
  };

  return (
    <div className="py-10 px-4 max-w-3xl mx-auto">
      <h2 className="text-3xl font-bold text-blue-900 mb-6">إضافة عقار جديد</h2>
      <form className="flex flex-col gap-6" onSubmit={handleSubmit}>
        <input type="text" placeholder="عنوان العقار" className="p-3 rounded-lg border border-gray-200" value={title} onChange={e => setTitle(e.target.value)} required />
        <input type="text" placeholder="الموقع" className="p-3 rounded-lg border border-gray-200" value={location} onChange={e => setLocation(e.target.value)} required />
        <input type="text" placeholder="السعر" className="p-3 rounded-lg border border-gray-200" value={price} onChange={e => setPrice(e.target.value)} required />
        <textarea placeholder="وصف العقار" className="p-3 rounded-lg border border-gray-200" value={description} onChange={e => setDescription(e.target.value)} required />
        <input type="file" accept="image/*" className="p-3 rounded-lg border border-gray-200" onChange={handleImageChange} />
        <button type="submit" className="bg-blue-700 text-white py-3 rounded-lg font-semibold" disabled={loading}>{loading ? "جاري الإضافة..." : "إضافة العقار"}</button>
      </form>
    </div>
  );
}
