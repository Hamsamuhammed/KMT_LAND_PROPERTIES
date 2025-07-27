// apps/web/src/pages/properties/[id].tsx
import React from "react";
import { useRouter } from "next/router";

// بيانات تجريبية مؤقتة
const propertyData = [
  {
    id: 1,
    title: "شقة فاخرة في التجمع الخامس",
    location: "القاهرة الجديدة - التجمع الخامس",
    price: "3,200,000 جنيه",
    image: "/images/sample1.jpg",
    description: "٣ غرف – ٢ حمام – تشطيب سوبر لوكس – استلام فوري",
    features: ["تشطيب كامل", "موقف سيارات", "حراسة 24/7", "قريبة من الخدمات"]
  },
  {
    id: 2,
    title: "فيلا عصرية في الشيخ زايد",
    location: "الشيخ زايد – كومباوند جرينز",
    price: "8,750,000 جنيه",
    image: "/images/sample2.jpg",
    description: "٥ غرف – ٤ حمام – جاردن – حمام سباحة خاص",
    features: ["جاردن", "حمام سباحة", "غرف واسعة", "تشطيب سوبر لوكس"]
  }
  // ...ضيفي وحدات تانية لو حبيتي
];

export default function PropertyDetailsPage() {
  const router = useRouter();
  const { id } = router.query;
  const property = propertyData.find((item) => item.id === Number(id));

  if (!property) {
    return (
      <div className="flex flex-col items-center justify-center min-h-[60vh]">
        <h2 className="text-2xl text-red-700 font-bold mb-4">العقار غير موجود!</h2>
        <a href="/properties" className="text-blue-700 underline">عودة للعقارات</a>
      </div>
    );
  }

  return (
    <div className="py-10 px-4 max-w-3xl mx-auto">
      <img src={property.image} alt={property.title} className="w-full rounded-xl mb-8 shadow-lg h-72 object-cover" />
      <h2 className="text-3xl font-bold text-blue-900 mb-2">{property.title}</h2>
      <div className="text-xl text-green-700 mb-2">{property.price}</div>
      <div className="text-gray-500 mb-6">{property.location}</div>
      <p className="text-base text-gray-700 mb-6">{property.description}</p>
      <div>
        <h3 className="text-lg font-bold mb-2">مميزات الوحدة:</h3>
        <ul className="list-disc pr-6 mb-6">
          {property.features?.map((feature, i) => (
            <li key={i} className="text-gray-700 mb-1">{feature}</li>
          ))}
        </ul>
      </div>
      <a
        href="https://wa.me/201234567890"
        target="_blank"
        rel="noopener"
        className="block w-full text-center py-3 rounded-xl bg-blue-700 text-white font-semibold text-xl shadow-md hover:bg-blue-900 transition"
      >
        تواصل بشأن العقار عبر واتساب
      </a>
    </div>
  );
}
