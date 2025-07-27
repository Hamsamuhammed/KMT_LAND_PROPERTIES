// apps/web/src/pages/admin/index.tsx
import React from "react";
import Link from "next/link";

export default function AdminDashboard() {
  // بيانات افتراضية - اربطيها بالباك اند لما تجهزي API
  const stats = {
    properties: 20,
    users: 200,
    messages: 10,
    pending: 4,
  };

  return (
    <div className="py-10 px-4 max-w-7xl mx-auto">
      <h1 className="text-4xl font-extrabold text-blue-900 mb-6">لوحة تحكم الأدمن</h1>
      <div className="grid grid-cols-2 md:grid-cols-4 gap-6 mb-10">
        <div className="bg-white p-6 rounded-xl shadow flex flex-col items-center">
          <span className="text-3xl text-blue-700 font-bold">{stats.properties}</span>
          <span className="text-gray-600 mt-1">عقار معروض</span>
        </div>
        <div className="bg-white p-6 rounded-xl shadow flex flex-col items-center">
          <span className="text-3xl text-green-700 font-bold">{stats.users}</span>
          <span className="text-gray-600 mt-1">مستخدم نشط</span>
        </div>
        <div className="bg-white p-6 rounded-xl shadow flex flex-col items-center">
          <span className="text-3xl text-yellow-500 font-bold">{stats.pending}</span>
          <span className="text-gray-600 mt-1">عقارات قيد الانتظار</span>
        </div>
        <div className="bg-white p-6 rounded-xl shadow flex flex-col items-center">
          <span className="text-3xl text-red-500 font-bold">{stats.messages}</span>
          <span className="text-gray-600 mt-1">رسائل جديدة</span>
        </div>
      </div>
      <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
        <Link href="/admin/properties" className="bg-blue-600 text-white p-6 rounded-xl shadow-lg hover:bg-blue-700 transition text-center font-bold">إدارة العقارات</Link>
        <Link href="/admin/users" className="bg-green-600 text-white p-6 rounded-xl shadow-lg hover:bg-green-700 transition text-center font-bold">إدارة المستخدمين</Link>
        <Link href="/admin/notifications" className="bg-yellow-500 text-white p-6 rounded-xl shadow-lg hover:bg-yellow-600 transition text-center font-bold">إرسال إشعار/تنبيه</Link>
      </div>
    </div>
  );
}
