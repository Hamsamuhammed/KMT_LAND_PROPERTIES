import React from "react";

const features = [
  { icon: "💡", title: "ذكاء اصطناعي", desc: "اقتراحات وأسعار عقارية فورية وتحليلات ذكية." },
  { icon: "🔒", title: "أمان وحماية", desc: "حماية متقدمة وتشفير كامل للبيانات والعقود." },
  { icon: "⚡", title: "سهولة وسرعة", desc: "واجهة سهلة جداً ونظام بحث متطور وسريع." },
];

const Features = () => (
  <section id="features" className="py-10">
    <h2 className="text-3xl font-bold text-center mb-8 text-yellow-800">مميزات المنصة</h2>
    <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
      {features.map((f, i) => (
        <div key={i} className="bg-white rounded-2xl shadow-lg p-6 text-center">
          <div className="text-5xl mb-4">{f.icon}</div>
          <h3 className="text-xl font-bold mb-2">{f.title}</h3>
          <p className="text-gray-600">{f.desc}</p>
        </div>
      ))}
    </div>
  </section>
);

export default Features;
