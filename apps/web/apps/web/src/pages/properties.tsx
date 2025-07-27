// apps/web/src/pages/properties.tsx
import React, { useEffect, useState } from "react";

type Property = {
  id: number;
  title: string;
  location: string;
  price: string;
  image: string;
  description?: string;
};

export default function PropertiesPage() {
  const [properties, setProperties] = useState<Property[]>([]);

  useEffect(() => {
    // ممكن تربطي ده بأي API لاحقًا
    setProperties([
      {
        id: 1,
        title: "شقة فاخرة في التجمع الخامس",
        location: "القاهرة الجديدة - التجمع الخامس",
        price: "3,200,000 جنيه",
        image: "/images/sample1.jpg",
        description: "٣ غرف – ٢ حمام – تشطيب سوبر لوكس – استلام فوري"
      },
      {
        id: 2,
        title: "فيلا عصرية في الشيخ زايد",
        location: "الشيخ زايد – كومباوند جرينز",
        price: "8,750,000 جنيه",
        image: "/images/sample2.jpg",
        description: "٥ غرف – ٤ حمام – جاردن – حمام سباحة خاص"
      }
      // ...ضيفي عقارات أكتر
    ]);
  }, []);

  return (
    <div className="py-10 px-4 max-w-7xl mx-auto">
      <h2 className="text-3xl font-bold text-blue-900 mb-10 text-center">جميع العقارات</h2>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
        {properties.map((property) => (
          <div
            key={property.id}
            className="bg-white rounded-2xl shadow-xl overflow-hidden flex flex-col hover:scale-105 transition"
          >
            <img src={property.image} alt={property.title} className="h-56 w-full object-cover" />
            <div className="p-5 flex flex-col gap-2 flex-1">
              <h3 className="text-xl font-bold text-blue-700">{property.title}</h3>
              <div className="text-gray-500">{property.location}</div>
              <div className="text-green-700 font-bold">{property.price}</div>
              <p className="text-gray-700 text-sm flex-1">{property.description}</p>
              <a href="/contact" className="mt-3 px-4 py-2 rounded-xl bg-blue-700 text-white hover:bg-blue-900 text-center font-semibold transition">
                تواصل بشأن الوحدة
              </a>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
