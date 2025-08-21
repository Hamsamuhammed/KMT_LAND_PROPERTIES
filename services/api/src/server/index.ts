import "dotenv/config";
import express from "express";
import cors from "cors";
import helmet from "helmet";
import compression from "compression";
import rateLimit from "express-rate-limit";
import routes from "./routes.js";

const app = express();

app.disable("x-powered-by");
app.use(express.json({ limit: "1mb" }));
app.use(helmet());
app.use(compression());

const origin = process.env.CORS_ORIGIN || "*";
app.use(cors({ origin }));

const limiter = rateLimit({
  windowMs: Number(process.env.RATE_WINDOW_MS || 60000),
  max: Number(process.env.RATE_MAX || 300)
});
app.use(limiter);

app.use("/api", routes);

const port = Number(process.env.PORT || 4000);
app.listen(port, () => {
  console.log(`[Aqario API] http://localhost:${port}/api/health`);
});