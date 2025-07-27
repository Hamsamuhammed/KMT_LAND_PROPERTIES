// apps/web/src/pages/index.tsx

import React from 'react';

export default function Home() {
  return (
    <main className="min-h-screen flex flex-col items-center justify-center bg-gradient-to-br from-blue-100 to-white">
      <img src="/images/logo.png" alt="KMT LAND PROPERTIES" className="w-40 mb-6" />
      <h1 className="text-4xl md:text-6xl font-extrabold text-blue-800 mb-4">
        KMT LAND PROPERTIES
      </h1>
      <p className="text-lg md:text-2xl text-gray-700 mb-6">
        أقوى منصة عقارات ذكية في مصر والعالم العربي — اكتشف وحدتك المثالية الآن!
      </p>
      <a
        href="/login"
        className="px-8 py-3 rounded-xl bg-blue-700 hover:bg-blue-900 text-white font-semibold text-xl shadow-xl transition"
      >
        تسجيل الدخول / سجل مجانًا
      </a>
      <div className="mt-12 flex gap-4">
        <a href="https://wa.me/201234567890" target="_blank">
          <img src="/images/whatsapp.svg" alt="WhatsApp" className="w-10" />
        </a>
        <a href="mailto:info@kmt.com" target="_blank">
          <img src="/images/email.svg" alt="Email" className="w-10" />
        </a>
        {/* ضيفي روابط السوشيال حسب رغبتك */}
      </div>
      <footer className="absolute bottom-6 text-gray-400 text-sm">
        جميع الحقوق محفوظة © {new Date().getFullYear()} KMT LAND PROPERTIES
      </footer>
    </main>
  );
}
