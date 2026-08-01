import cors from "cors";
import express from "express";
import { mkdir } from "node:fs/promises";
import { dirname } from "node:path";
import { JSONFilePreset } from "lowdb/node";

const app = express();
const port = Number(process.env.PORT ?? 8080);

const defaultData = [{ title: "dada", price: 43 }];
const dbPath = "data/db.json";
await mkdir(dirname(dbPath), { recursive: true });
const db = await JSONFilePreset(dbPath, defaultData);

app.use(express.json());
app.use(cors("*"));

app.get("/", async (_req, res) => {
  await db.read();
  res.json(db.data);
});

app.post("/", async (req, res) => {
  const { title, price } = req.body ?? {};

  if (
    typeof title !== "string" ||
    title.trim() === "" ||
    typeof price !== "number"
  ) {
    return res.status(400).json({ error: "title and price are required" });
  }

  await db.read();
  db.data.push({ title: title.trim(), price });
  await db.write();
  res.status(201).json(db.data);
});

app.delete("/", async (req, res) => {
  const { title } = req.body ?? {};

  if (typeof title !== "string" || title.trim() === "") {
    return res.status(400).json({ error: "title is required" });
  }

  await db.read();
  db.data = db.data.filter((product) => product.title !== title.trim());
  await db.write();
  res.json(db.data);
});

app.get("/health", (_req, res) => {
  res.json({ status: "ok" });
});

app.listen(port, () => {
  console.log(`Server listening on port ${port}`);
});
