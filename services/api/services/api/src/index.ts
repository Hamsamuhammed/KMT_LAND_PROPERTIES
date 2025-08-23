import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import propertiesRouter from "./routes/properties";
import usersRouter from "./routes/users";

dotenv.config();

const app = express();
const PORT = process.env.PORT || 4000;

// Middlewares
app.use(cors());
app.use(express.json());

// Routes
app.use("/api/properties", propertiesRouter);
app.use("/api/users", usersRouter);

// Default route
app.get("/", (_req, res) => {
  res.send({ message: "KMT LAND PROPERTIES API is running 🚀" });
});

// Start server
app.listen(PORT, () => {
  console.log(`✅ API running on http://localhost:${PORT}`);
});
