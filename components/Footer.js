import React from "react";

const Footer = () => (
  <footer className="bg-yellow-700 text-white py-6 mt-12 rounded-2xl shadow-inner text-center" id="contact">
    <p>
      © {new Date().getFullYear()} KMT Land Properties | جميع الحقوق محفوظة | تصميم وبرمجة همسة مجدي وفريق KMT
    </p>
    <div className="flex justify-center gap-4 mt-2 text-2xl">
      <a href="https://wa.me/201234567890" target="_blank" rel="noopener noreferrer" title="WhatsApp">🟢</a>
      <a href="https://t.me/username" target="_blank" rel="noopener noreferrer" title="Telegram">📢</a>
      <a href="https://www.facebook.com/yourpage" target="_blank" rel="noopener noreferrer" title="Facebook">📘</a>
      <a href="https://www.instagram.com/yourpage" target="_blank" rel="noopener noreferrer" title="Instagram">📸</a>
      <a href="https://www.tiktok.com/@yourpage" target="_blank" rel="noopener noreferrer" title="Tiktok">🎵</a>
    </div>
    <div className="mt-1">للتواصل: <a href="mailto:info@kmtland.com" className="underline">info@kmtland.com</a></div>
  </footer>
);

export default Footer;
