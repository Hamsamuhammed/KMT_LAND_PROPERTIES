import React, { useState } from "react";

// بيانات تجريبية (هتتغير لما يتربط مع backend)
const initialProperties = [
  {
    id: 1,
    title: "شقة فاخرة في التجمع الخامس",
    location: "القاهرة الجديدة - التجمع الخامس",
    price: "3,200,000 جنيه",
    image: "/images/sample1.jpg",
  },
  {
    id: 2,
    title: "فيلا عصرية في الشيخ زايد",
    location: "الشيخ زايد – كومباوند جرينز",
    price: "8,750,000 جنيه",
    image: "/images/sample2.jpg",
  }
];

export default function AdminDashboard() {
  const [properties, setProperties] = useState(initialProperties);
  const [showForm, setShowForm] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState({
    id: null,
    title: "",
    location: "",
    price: "",
    image: "",
  });

  // Reset form
  const resetForm = () => {
    setForm({ id: null, title: "", location: "", price: "", image: "" });
    setEditing(null);
    setShowForm(false);
  };

  // Handle create/edit property
  const handleSubmit = (e) => {
    e.preventDefault();
    if (editing) {
      setProperties((prev) =>
        prev.map((prop) =>
          prop.id === editing.id ? { ...form, id: editing.id } : prop
        )
      );
    } else {
      setProperties((prev) => [
        ...prev,
        { ...form, id: Date.now() }
      ]);
    }
    resetForm();
  };

  // Handle edit
  const handleEdit = (prop) => {
    setEditing(prop);
    setForm(prop);
    setShowForm(true);
  };

  // Handle delete
  const handleDelete = (id) => {
    if (window.confirm("متأكد من حذف العقار؟")) {
      setProperties((prev) => prev.filter((prop) => prop.id !== id));
    }
  };

  return (
    <div className="py-10 px-4 max-w-5xl mx-auto">
      <h2 className="text-3xl font-bold text-blue-900 mb-8 text-center">لوحة تحكم الأدمن</h2>
      <div className="flex justify-end mb-8">
        <button
          onClick={() => {
            setShowForm(true);
            setEditing(null);
            setForm({ id: null, title: "", location: "", price: "", image: "" });
          }}
          className="bg-green-600 text-white px-6 py-2 rounded-xl shadow hover:bg-green-800"
        >
          + إضافة عقار جديد
        </button>
      </div>
      {showForm && (
        <form
          onSubmit={handleSubmit}
          className="bg-white p-6 rounded-xl shadow-xl mb-10 flex flex-col gap-3"
        >
          <input
            type="text"
            placeholder="عنوان العقار"
            className="p-3 rounded-lg border border-gray-200"
            value={form.title}
            onChange={(e) => setForm({ ...form, title: e.target.value })}
            required
          />
          <input
            type="text"
            placeholder="الموقع"
            className="p-3 rounded-lg border border-gray-200"
            value={form.location}
            onChange={(e) => setForm({ ...form, location: e.target.value })}
            required
          />
          <input
            type="text"
            placeholder="السعر"
            className="p-3 rounded-lg border border-gray-200"
            value={form.price}
            onChange={(e) => setForm({ ...form, price: e.target.value })}
            required
          />
          <input
            type="text"
            placeholder="رابط صورة العقار"
            className="p-3 rounded-lg border border-gray-200"
            value={form.image}
            onChange={(e) => setForm({ ...form, image: e.target.value })}
          />
          <div className="flex gap-3 mt-3">
            <button
              type="submit"
              className="bg-blue-700 text-white px-6 py-2 rounded-xl hover:bg-blue-900"
            >
              {editing ? "تعديل العقار" : "إضافة العقار"}
            </button>
            <button
              type="button"
              className="bg-gray-400 text-white px-4 py-2 rounded-xl hover:bg-gray-600"
              onClick={resetForm}
            >
              إلغاء
            </button>
          </div>
        </form>
      )}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {properties.map((prop) => (
          <div key={prop.id} className="bg-white rounded-xl shadow-lg p-5 flex gap-5">
            <img
              src={prop.image || "/images/logo.png"}
              alt={prop.title}
              className="w-36 h-36 object-cover rounded-xl border"
            />
            <div className="flex flex-col flex-1">
              <div className="font-bold text-blue-800 text-lg mb-2">{prop.title}</div>
              <div className="text-gray-500 mb-1">{prop.location}</div>
              <div className="text-green-700 font-bold mb-3">{prop.price}</div>
              <div className="flex gap-2 mt-auto">
                <button
                  onClick={() => handleEdit(prop)}
                  className="bg-yellow-400 text-white px-4 py-1 rounded hover:bg-yellow-600"
                >
                  تعديل
                </button>
                <button
                  onClick={() => handleDelete(prop.id)}
                  className="bg-red-600 text-white px-4 py-1 rounded hover:bg-red-800"
                >
                  حذف
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
