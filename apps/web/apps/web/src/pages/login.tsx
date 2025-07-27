import React, { useState } from "react";

export default function LoginPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  // دي function افتراضية، هتتعدل لما تربطي API
  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError("");
    try {
      // هنا تربطي بAPI حقيقي لاحقاً
      if (email === "demo@kmt.com" && password === "123456") {
        alert("تم تسجيل الدخول بنجاح (تجربة)!");
        // هنا حطي navigate أو setCookie/token أو أي عملية بعد الدخول
      } else {
        setError("الإيميل أو كلمة المرور غير صحيحة.");
      }
    } catch (e) {
      setError("حدث خطأ أثناء تسجيل الدخول.");
    }
    setLoading(false);
  };

  return (
    <div className="flex flex-col items-center justify-center min-h-[70vh]">
      <div className="bg-white shadow-2xl rounded-2xl p-8 max-w-md w-full">
        <h2 className="text-3xl font-bold mb-6 text-blue-900 text-center">تسجيل الدخول</h2>
        <form className="flex flex-col gap-4" onSubmit={handleLogin}>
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
          <button
            type="submit"
            className="bg-blue-700 hover:bg-blue-900 text-white py-3 rounded-lg font-semibold text-lg transition"
            disabled={loading}
          >
            {loading ? "جاري الدخول..." : "دخول"}
          </button>
        </form>
        <div className="text-sm text-gray-500 mt-6 text-center">
          ليس لديك حساب؟{" "}
          <a href="/register" className="text-blue-700 underline hover:text-blue-900">
            أنشئ حساب جديد
          </a>
        </div>
      </div>
    </div>
  );
}
