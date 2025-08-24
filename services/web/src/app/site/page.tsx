"use client";
import { useState } from "react";
export default function SitePage(){
  const [form,setForm]=useState({name:"",phone:"",email:""});
  const [msg,setMsg]=useState<string|undefined>();
  async function submit(e:React.FormEvent){e.preventDefault();
    const r = await fetch("/api/leads/submit",{method:"POST",body:JSON.stringify(form)});
    const j = await r.json(); setMsg(j.ok?"تم الاستلام 👌":j.error||"فشل");
  }
  return (<main className="min-h-screen p-6 flex items-center justify-center bg-gray-50">
    <form onSubmit={submit} className="bg-white rounded-2xl shadow p-6 space-y-3 w-full max-w-md">
      <h1 className="text-2xl font-bold">احجز استشارة عقارية</h1>
      <input className="w-full border rounded p-2" placeholder="الاسم"  onChange={e=>setForm({...form,name:e.target.value})}/>
      <input className="w-full border rounded p-2" placeholder="الموبايل" onChange={e=>setForm({...form,phone:e.target.value})}/>
      <input className="w-full border rounded p-2" placeholder="الإيميل" onChange={e=>setForm({...form,email:e.target.value})}/>
      <button className="w-full bg-black text-white rounded-lg py-2">إرسال</button>
      {msg && <p className="text-center">{msg}</p>}
    </form></main>);
}
