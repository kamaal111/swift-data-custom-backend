import { serve } from "@hono/node-server";
import { logger } from "hono/logger";
import { createClient } from "@libsql/client";
import { drizzle } from "drizzle-orm/libsql";
import { eq, gt } from "drizzle-orm";
import { Hono } from "hono";
import z from "zod";

import env from "./env.ts";
import { books } from "./db/schema.ts";

type BookDto = {
  id: string;
  title: string;
  author: string;
  updatedAt: string;
  deletedAt: string | null;
};

const BookInputSchema = z.object({
  id: z.uuid(),
  title: z.string().nonempty(),
  author: z.string().nonempty(),
});

const app = new Hono().use(logger());
const client = createClient({ url: env.DB_FILE_NAME });
const db = drizzle({ client });

function bookToDTO(book: typeof books.$inferSelect): BookDto {
  return {
    id: book.id,
    title: book.title,
    author: book.author,
    updatedAt: book.updatedAt.toISOString(),
    deletedAt: book.deletedAt?.toISOString() ?? null,
  };
}

app.get("/books", async (c) => {
  const since = c.req.query("since");
  const rows = since
    ? await db
        .select()
        .from(books)
        .where(gt(books.updatedAt, new Date(since)))
    : await db.select().from(books);

  return c.json(rows.map(bookToDTO));
});

app.post("/books", async (c) => {
  const rawBody = await c.req.json();
  const body = BookInputSchema.parse(rawBody);
  const [row] = await db
    .insert(books)
    .values({ id: body.id, title: body.title, author: body.author })
    .onConflictDoUpdate({
      target: books.id,
      set: { title: body.title, author: body.author },
    })
    .returning();

  return c.json(bookToDTO(row));
});

app.delete("/books/:id", async (c) => {
  const id = c.req.param("id");
  const now = new Date();
  const [row] = await db
    .update(books)
    .set({ deletedAt: now, updatedAt: now })
    .where(eq(books.id, id))
    .returning();
  if (!row) {
    return c.json({ error: "Book not found" }, 404);
  }

  return c.json(bookToDTO(row));
});

serve({ fetch: app.fetch, port: env.PORT }, (info) => {
  console.log(`Server is running on http://localhost:${info.port}`);
});
