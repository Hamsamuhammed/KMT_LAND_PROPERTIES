"use client";
async function jpost(path:string, body:any={}){ const r=await fetch(path,{method:"POST",body:JSON.stringify(body)}); return r.json(); }
export default function MarketingDash(){
  const ask=(q:string)=>prompt(q)||"";
  return (<main className="p-6 space-y-4">
    <h1 className="text-3xl font-bold">Marketing Hub</h1>

    <section className="space-y-2">
      <h2 className="text-xl font-semibold">Messaging</h2>
      <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
        <button onClick={()=>jpost("/api/marketing/send-whatsapp",{to:ask("رقم؟"),text:ask("النص؟")})} className="bg-emerald-600 text-white rounded-lg py-2 px-3">WhatsApp Text</button>
        <button onClick={()=>jpost("/api/marketing/whatsapp/template",{to:ask("رقم؟"),template:ask("اسم التيمبلت؟ (مثال: hello_world)")})} className="bg-emerald-700 text-white rounded-lg py-2 px-3">WhatsApp Template</button>
        <button onClick={()=>jpost("/api/marketing/whatsapp/media",{to:ask("رقم؟"),mediaUrl:ask("رابط صورة/فيديو؟"),caption:ask("Caption؟"),kind:ask("image|video|document")||"image"})} className="bg-emerald-800 text-white rounded-lg py-2 px-3">WhatsApp Media</button>

        <button onClick={()=>jpost("/api/marketing/send-telegram",{text:ask("Telegram نص؟")})} className="bg-sky-600 text-white rounded-lg py-2 px-3">Telegram Text</button>
        <button onClick={()=>jpost("/api/marketing/send-telegram-photo",{photoUrl:ask("Telegram صورة URL؟"),caption:ask("Caption؟")})} className="bg-sky-700 text-white rounded-lg py-2 px-3">Telegram Photo</button>

        <button onClick={()=>jpost("/api/marketing/instagram-publish",{imageUrl:ask("IG صورة URL؟"),caption:ask("Caption؟")})} className="bg-pink-600 text-white rounded-lg py-2 px-3">Instagram Image</button>
        <button onClick={()=>jpost("/api/marketing/instagram-publish-video",{videoUrl:ask("IG فيديو URL؟"),caption:ask("Caption؟")})} className="bg-pink-700 text-white rounded-lg py-2 px-3">Instagram Video</button>
      </div>
    </section>

    <section className="space-y-2">
      <h2 className="text-xl font-semibold">Audiences & CSV</h2>
      <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
        <button onClick={()=>jpost("/api/marketing/sample")} className="bg-gray-800 text-white rounded-lg py-2 px-3">توليد Leads عينة</button>
        <button onClick={()=>jpost("/api/marketing/generate-facebook")} className="bg-black text-white rounded-lg py-2 px-3">توليد Facebook CSV</button>
        <button onClick={()=>jpost("/api/marketing/generate-snapchat")} className="bg-yellow-500 rounded-lg py-2 px-3">توليد Snapchat CSV</button>
        <a className="bg-indigo-600 text-white rounded-lg py-2 px-3 text-center" href="/site">فتح Landing</a>
      </div>
      <p className="text-sm opacity-80">ستجدي الملفات تحت: <code>services/marketing/exports/</code></p>
    </section>
  </main>);
}

{/* Extra Messaging */}
<div className="grid grid-cols-2 md:grid-cols-3 gap-3">
  <button onClick={()=>jpost("/api/marketing/whatsapp/document",{to:prompt("To?")||"",docUrl:prompt("Doc URL?")||"",filename:prompt("Filename?")||"file.pdf"})}
    className="bg-emerald-900 text-white rounded-lg py-2 px-3">WhatsApp Document</button>
  <button onClick={()=>jpost("/api/marketing/telegram/send-video",{videoUrl:prompt("Telegram video URL?")||""})}
    className="bg-sky-800 text-white rounded-lg py-2 px-3">Telegram Video</button>
  <button onClick={()=>jpost("/api/marketing/instagram/publish-carousel",{imageUrls:(prompt("Carousel URLs (comma)")||"").split(",").map(s=>s.trim()).filter(Boolean),caption:prompt("Caption?")||""})}
    className="bg-pink-800 text-white rounded-lg py-2 px-3">Instagram Carousel</button>
  <button onClick={()=>jpost("/api/marketing/upload-drive",{name:prompt("File name?")||"note.txt",content:prompt("Content?")||""})}
    className="bg-indigo-700 text-white rounded-lg py-2 px-3">Upload (local)</button>
  <a className="bg-gray-700 text-white rounded-lg py-2 px-3 text-center" href="/api/marketing/report/weekly">عرض تقرير أسبوعي</a>
</div>
