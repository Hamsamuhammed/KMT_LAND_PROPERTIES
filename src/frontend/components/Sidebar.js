import Link from "next/link";

export default function Sidebar() {
  return (
    <aside className="w-56 bg-primary text-white rounded-xl p-5 flex flex-col gap-4 min-h-[80vh] shadow-lg">
      <Link href="/" className="font-bold text-lg">الرئيسية</Link>
      <Link href="/add" className="hover:underline">إضافة عقار</Link>
      <Link href="/admin" className="hover:underline">لوحة المدير</Link>
      <Link href="/offers" className="hover:underline">العروض اليومية</Link>
      <Link href="/policies" className="hover:underline">سياسة الاستخدام</Link>
    </aside>
  );
}
