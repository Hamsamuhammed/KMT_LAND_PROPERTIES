import React from "react";

const Hero = () => (
  <section className="bg-gradient-to-r from-yellow-200 via-yellow-100 to-white py-16 px-6 text-center rounded-2xl shadow-xl mb-8">
    <h1 className="text-4xl font-bold mb-4 text-yellow-800">KMT Land Properties</h1>
    <p className="text-lg mb-6 text-gray-600">
      منصتك الذكية الأولى لإدارة وبيع وشراء العقارات بأمان وذكاء واحترافية.
    </p>
    <a href="#properties" className="bg-yellow-500 hover:bg-yellow-600 text-white px-8 py-3 rounded-xl font-semibold shadow">
      تصفح العقارات الآن
    </a>
  </section>
);

export default Hero;
