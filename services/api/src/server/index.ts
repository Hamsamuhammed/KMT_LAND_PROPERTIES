import express from "express";
import cors from "cors";
import helmet from "helmet";
import properties from "../routes/properties.js";

const app = express();
app.use(cors());
app.use(helmet());
app.use(express.json());

app.get("/api/health", (_req, res) => res.json({ ok: true, service: "api" }));
app.use("/api/properties", properties);

const PORT = process.env.PORT || 4000;
app.listen(PORT, () => {
  console.log(`[API] http://localhost:${PORT}`);
});
