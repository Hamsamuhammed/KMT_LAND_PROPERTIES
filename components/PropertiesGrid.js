import React from "react";

const dummyProperties = [
  { id: 1, title: "شقة بالتجمع الخامس", price: "2,500,000 ج", img: "/property1.jpg" },
  { id: 2, title: "فيلا في العاصمة الإدارية", price: "8,400,000 ج", img: "/property2.jpg" },
  { id: 3, title: "استوديو في الشيخ زايد", price: "1,100,000 ج", img: "/property3.jpg" },
];

const PropertiesGrid = () => (
  <section id="properties" className="my-8">
    <h2 className="text-3xl font-bold mb-6 text-center">أحدث العقارات</h2>
    <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-8">
      {dummyProperties.map((prop) => (
        <div key={prop.id} className="bg-white rounded-2xl shadow-lg p-4 flex flex-col items-center">
          <img src={prop.img} alt={prop.title} className="rounded-xl h-40 w-full object-cover mb-3" />
          <h3 className="text-xl font-bold mb-2">{prop.title}</h3>
          <span className="text-yellow-700 font-semibold">{prop.price}</span>
        </div>
      ))}
    </div>
  </section>
);

export default PropertiesGrid;
