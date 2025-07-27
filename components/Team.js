import React from "react";

const team = [
  { name: "همسة مجدي", role: "المدير التنفيذي", img: "/team1.jpg" },
  { name: "محمد علي", role: "مطور برمجيات", img: "/team2.jpg" },
  { name: "سارة خالد", role: "تسويق رقمي", img: "/team3.jpg" },
];

const Team = () => (
  <section id="team" className="py-10">
    <h2 className="text-3xl font-bold text-center mb-8 text-yellow-800">فريق العمل</h2>
    <div className="flex justify-center gap-10 flex-wrap">
      {team.map((m, i) => (
        <div key={i} className="bg-white rounded-2xl shadow-lg p-5 text-center w-64">
          <img src={m.img} alt={m.name} className="rounded-full w-28 h-28 mx-auto mb-4 object-cover" />
          <h4 className="font-bold text-lg">{m.name}</h4>
          <p className="text-gray-500">{m.role}</p>
        </div>
      ))}
    </div>
  </section>
);

export default Team;
