import React from "react";

export default function Home() {
  return (
    <main className="flex flex-col items-center justify-center min-h-[75vh] px-4 py-8">
      <img src="/images/logo.png" alt="KMT LAND PROPERTIES" className="w-32 mb-6" />
      <h1 className="text-4xl md:text-6xl font-extrabold text-blue-900 mb-4">
        KMT LAND PROPERTIES
      </h1>
      <p className="text-lg md:text-2xl text-gray-700 mb-8 text-center max-w-xl">
        منصة عقارية ذكية لبيع وشراء العقارات في مصر والعالم العربي. اكتشف وحدتك الأنسب بسهولة وبأحدث تقنيات الذكاء الاصطناعي!
      </p>
      <div className="flex gap-6 mb-8">
        <a href="/properties" className="bg-green-600 text-white px-8 py-3 rounded-xl shadow-lg text-lg hover:bg-green-800 transition">تصفح العقارات</a>
        <a href="/login" className="bg-blue-700 text-white px-8 py-3 rounded-xl shadow-lg text-lg hover:bg-blue-900 transition">دخول</a>
      </div>
      <div className="flex gap-4">
        <a href="https://wa.me/201234567890" target="_blank" rel="noopener">
          <img src="/images/whatsapp.svg" alt="WhatsApp" className="w-8" />
        </a>
        <a href="mailto:info@kmt.com" target="_blank" rel="noopener">
          <img src="/images/email.svg" alt="Email" className="w-8" />
        </a>
      </div>
    </main>
  );
}
