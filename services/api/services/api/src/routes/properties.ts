import { Router } from "express";
import { Property } from "../types";

const router = Router();

// Mock data (replace with DB later)
let properties: Property[] = [
  {
    id: "1",
    title: "Luxury Apartment in New Cairo",
    location: "New Cairo",
    price: 2500000,
    image: "https://via.placeholder.com/300"
  },
  {
    id: "2",
    title: "Villa in North Coast",
    location: "North Coast",
    price: 7500000,
    image: "https://via.placeholder.com/300"
  }
];

// GET all properties
router.get("/", (_req, res) => {
  res.json(properties);
});

// GET property by ID
router.get("/:id", (req, res) => {
  const property = properties.find((p) => p.id === req.params.id);
  if (!property) return res.status(404).json({ error: "Property not found" });
  res.json(property);
});

// POST add new property
router.post("/", (req, res) => {
  const newProperty: Property = {
    id: (properties.length + 1).toString(),
    ...req.body
  };
  properties.push(newProperty);
  res.status(201).json(newProperty);
});

export default router;
