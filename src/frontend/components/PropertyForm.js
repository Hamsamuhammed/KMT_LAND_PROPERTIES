"use client";
import { useState } from "react";

export default function PropertyForm() {
  const [form, setForm] = useState({
    title: "", price: "", area: "", description: ""
  });
  const [msg, setMsg] = useState("");

  const handleChange = e => setForm({ ...form, [e.target.name]: e.target.value });
  const handleSubmit = async e => {
    e.preventDefault();
    // هنا ربط مع الباك اند الفعلي
    setMsg("تم إرسال العقار! سيتم مراجعته والتواصل معك قريبًا.");
  };

  return (
    <form onSubmit={handleSubmit} className="bg-white p-6 rounded-2xl shadow max-w-lg">
      <label className="block mb-2">عنوان العقار</label>
      <input name="title" className="mb-4 p-2 border w-full rounded" value={form.title} onChange={handleChange} required />

      <label className="block mb-2">السعر</label>
      <input name="price" type="number" className="mb-4 p-2 border w-full rounded" value={form.price} onChange={handleChange} required />

      <label className="block mb-2">المساحة (متر)</label>
      <input name="area" type="number" className="mb-4 p-2 border w-full rounded" value={form.area} onChange={handleChange} required />

      <label className="block mb-2">الوصف</label>
      <textarea name="description" className="mb-4 p-2 border w-full rounded" value={form.description} onChange={handleChange} required />

      <button type="submit" className="bg-accent text-white font-bold py-2 px-6 rounded-xl mt-2">
        إضافة العقار
      </button>
      {msg && <p className="mt-3 text-green-700">{msg}</p>}
    </form>
  );
}
