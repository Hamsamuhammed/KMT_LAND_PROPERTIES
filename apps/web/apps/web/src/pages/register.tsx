import React, { useState } from "react";

export default function RegisterPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [fullname, setFullname] = useState("");
  const [loading, setLoading] = useState(false);
  const [success, setSuccess] = useState("");
  const [error, setError] = useState("");

  const handleRegister = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError("");
    setSuccess("");
    try {
      // اربطي بAPI حقيقي لاحقًا هنا
      if (email && password && fullname) {
        setSuccess("تم إنشاء الحساب بنجاح! يمكنك تسجيل الدخول الآن.");
        setEmail("");
        setPassword("");
        setFullname("");
      } else {
        setError("يرجى ملء جميع البيانات المطلوبة.");
      }
    } catch (e) {
      setError("حدث خطأ أثناء إنشاء الحساب.");
    }
    setLoading(false);
  };

  return (
    <div className="flex flex-col items-center justify-center min-h-[70vh]">
      <div className="bg-white shadow-2xl rounded-2xl p-8 max-w-md w-full">
        <h2 className="text-3xl font-bold mb-6 text-blue-900 text-center">إنشاء حساب جديد</h2>
        <form className="flex flex-col gap-4" onSubmit={handleRegister}>
          <input
            type="text"
            placeholder="الاسم الكامل"
            className="p-3 rounded-lg border border-gray-200 focus:outline-none focus:border-blue-700"
            value={fullname}
            onChange={e => setFullname(e.target.value)}
            required
          />
          <input
            type="email"
            placeholder="البريد الإلكتروني"
            className="p-3 rounded-lg border border-gray-200 focus:outline-none focus:border-blue-700"
            value={email}
            onChange={e => setEmail(e.target.value)}
            required
          />
          <input
            type="password"
            placeholder="كلمة المرور"
            className="p-3 rounded-lg border border-gray-200 focus:outline-none focus:border-blue-700"
            value={password}
            onChange={e => setPassword(e.target.value)}
            required
          />
          {error && <div className="text-red-600 text-center">{error}</div>}
          {success && <div className="text-green-600 text-center">{success}</div>}
          <button
            type="submit"
            className="bg-green-600 hover:bg-green-800 text-white py-3 rounded-lg font-semibold text-lg transition"
            disabled={loading}
          >
            {loading ? "جاري التسجيل..." : "إنشاء حساب"}
          </button>
        </form>
        <div className="text-sm text-gray-500 mt-6 text-center">
          لديك حساب بالفعل؟{" "}
          <a href="/login" className="text-blue-700 underline hover:text-blue-900">
            تسجيل الدخول
          </a>
        </div>
      </div>
    </div>
  );
}
