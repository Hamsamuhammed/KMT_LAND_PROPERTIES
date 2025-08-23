import { Router } from "express";
const r = Router();
r.get("/", (_req, res) => {
  res.json([
    { id: 1, title: "Modern Apartment", price: 2500000, location: "New Cairo" },
    { id: 2, title: "Villa with Garden", price: 8000000, location: "Sheikh Zayed" }
  ]);
});
export default r;
