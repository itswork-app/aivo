import { Elysia } from "elysia";
import { cors } from "@elysiajs/cors";
import { swagger } from "@elysiajs/swagger";

const app = new Elysia()
  .use(cors())
  .use(swagger())
  .get("/", () => ({
    status: "online",
    service: "Aivo Gateway",
    version: "1.0.0-genesis"
  }))
  .get("/health", () => "OK")
  .listen(3001);

console.log(
  `🚀 Aivo Gateway is running at ${app.server?.hostname}:${app.server?.port}`
);
