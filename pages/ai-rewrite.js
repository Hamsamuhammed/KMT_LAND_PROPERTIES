import { useState } from "react";
import api from "@/api/axios";
export default function AIRewrite() {
  const [msg, setMsg] = useState("");
  const [res, setRes] = useState("");
  return (
    <div className="p-8">
      <textarea className="w-full border rounded-xl p-3 mb-3" value={msg} onChange={e => setMsg(e.target.value)} />
      <button className="bg-blue-700 text-white px-6 py-2 rounded-xl"
        onClick={async () => {
          const r = await api.post("/ai/rewrite", { message: msg });
          setRes(r.data.result);
        }}>
        إعادة الصياغة بالذكاء الاصطناعي
      </button>
      <div className="mt-4 bg-gray-100 rounded-xl p-4">{res}</div>
    </div>
  );
}
