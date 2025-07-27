// apps/web/src/pages/admin/users.tsx
import React, { useState } from "react";

type User = { id: number; name: string; email: string; role: "user" | "admin" | "agent"; status: "active" | "blocked" };

export default function AdminUsers() {
  const [users, setUsers] = useState<User[]>([
    { id: 1, name: "همسة مجدي", email: "hemsa@kmt.com", role: "admin", status: "active" },
    { id: 2, name: "محمد علي", email: "mohamed@kmt.com", role: "agent", status: "active" },
    { id: 3, name: "سارة حسين", email: "sara@kmt.com", role: "user", status: "blocked" },
  ]);

  const handleBlock = (id: number) => setUsers(users.map(u => u.id === id ? { ...u, status: u.status === "active" ? "blocked" : "active" } : u));

  return (
    <div className="py-10 px-4 max-w-5xl mx-auto">
      <h2 className="text-3xl font-bold text-blue-900 mb-6">إدارة المستخدمين</h2>
      <table className="min-w-full border rounded-xl overflow-hidden bg-white shadow">
        <thead>
          <tr className="bg-gray-100 text-gray-700">
            <th className="py-3 px-2">الاسم</th>
            <th className="py-3 px-2">الإيميل</th>
            <th className="py-3 px-2">الدور</th>
            <th className="py-3 px-2">الحالة</th>
            <th className="py-3 px-2">إجراءات</th>
          </tr>
        </thead>
        <tbody>
          {users.map(u => (
            <tr key={u.id} className="border-t">
              <td className="py-2 px-2">{u.name}</td>
              <td className="py-2 px-2">{u.email}</td>
              <td className="py-2 px-2">{u.role === "admin" ? "أدمن" : u.role === "agent" ? "وسيط" : "مستخدم"}</td>
              <td className={`py-2 px-2 ${u.status === "blocked" ? "text-red-500" : "text-green-600"}`}>{u.status === "active" ? "نشط" : "محظور"}</td>
              <td className="py-2 px-2">
                <button onClick={() => handleBlock(u.id)} className="bg-yellow-500 text-white px-3 py-1 rounded-lg">
                  {u.status === "active" ? "حظر" : "إعادة تفعيل"}
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
