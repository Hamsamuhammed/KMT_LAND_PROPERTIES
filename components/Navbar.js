import React from "react";

const Navbar = () => (
  <nav className="flex items-center justify-between py-4 px-8 bg-white shadow mb-4 rounded-2xl">
    <div className="text-2xl font-bold text-yellow-700">KMT Land</div>
    <ul className="flex gap-8 text-md font-semibold">
      <li><a href="#" className="hover:text-yellow-600 cursor-pointer">الرئيسية</a></li>
      <li><a href="#properties" className="hover:text-yellow-600 cursor-pointer">عقارات</a></li>
      <li><a href="#features" className="hover:text-yellow-600 cursor-pointer">مميزات</a></li>
      <li><a href="#team" className="hover:text-yellow-600 cursor-pointer">فريق العمل</a></li>
      <li><a href="#contact" className="hover:text-yellow-600 cursor-pointer">تواصل</a></li>
    </ul>
  </nav>
);

export default Navbar;
