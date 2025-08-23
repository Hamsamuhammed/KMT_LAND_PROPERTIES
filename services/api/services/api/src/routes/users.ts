import { Router } from "express";

const router = Router();

// Mock users (replace with DB later)
let users = [
  { id: "1", name: "Hamsa", email: "hamsa@example.com" },
  { id: "2", name: "User Two", email: "user2@example.com" }
];

// GET all users
router.get("/", (_req, res) => {
  res.json(users);
});

// GET user by ID
router.get("/:id", (req, res) => {
  const user = users.find((u) => u.id === req.params.id);
  if (!user) return res.status(404).json({ error: "User not found" });
  res.json(user);
});

// POST add user
router.post("/", (req, res) => {
  const newUser = {
    id: (users.length + 1).toString(),
    ...req.body
  };
  users.push(newUser);
  res.status(201).json(newUser);
});

export default router;
