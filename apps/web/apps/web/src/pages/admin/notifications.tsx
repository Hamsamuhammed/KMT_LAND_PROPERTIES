// apps/web/src/pages/admin/notifications.tsx
import React, { useState } from "react";

export default function AdminNotifications() {
  const [message, setMessage] = useState("");
  const [success, setSuccess] = useState("");

  const handleSend = (e: React.FormEvent) => {
    e.preventDefault();
    // اربطيها بالAPI أو بوت تليجرام أو غيره
    setTimeout(() => {
      setSuccess("تم إرسال الإشعار لجميع المستخدمين!");
      setMessage("");
    }, 700);
  };

  return (
    <div className="py-10 px-4 max-w-xl mx-auto">
      <h2 className="text-2xl font-bold mb-4">إرسال إشعار جماعي</h2>
      <form className="flex flex-col gap-4" onSubmit={handleSend}>
        <textarea
          className="p-3 rounded-lg border border-gray-200"
          placeholder="اكتب نص الإشعار هنا..."
          value={message}
          onChange={e => setMessage(e.target.value)}
          required
        />
        <button type="submit" className="bg-yellow-500 text-white py-3 rounded-lg font-semibold">إرسال الإشعار</button>
        {success && <div className="text-green-600 text-center mt-3">{success}</div>}
      </form>
    </div>
  );
}
