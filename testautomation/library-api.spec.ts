import { randomUUID } from "node:crypto";
import { expect, test } from "@playwright/test";

const unknownBookId = "9223372036854775807";

function uniqueBook() {
  const uniqueId = randomUUID();
  return {
    title: `Playwright API test ${uniqueId}`,
    author: `Synthetic author ${uniqueId}`,
  };
}

test("GET /api/books returns a JSON array", async ({ request }) => {
  const response = await request.get("/api/books");

  expect(response.status()).toBe(200);
  expect(response.headers()["content-type"]).toContain("application/json");
  expect(await response.json()).toEqual(expect.any(Array));
});

test("creates an available book and retrieves it by ID", async ({ request }) => {
  const book = uniqueBook();
  const response = await request.post("/api/books", { data: book });

  expect(response.status()).toBe(201);
  const created = await response.json();
  expect(created).toMatchObject({
    title: book.title,
    author: book.author,
    available: true,
  });
  expect(created.id).toEqual(expect.any(Number));
  expect(created.id).toBeGreaterThan(0);

  const location = response.headers().location;
  expect(location).toBeTruthy();
  if (!location) {
    throw new Error("POST /api/books did not return a Location header.");
  }
  const locationUrl = new URL(location, "http://localhost");
  expect(locationUrl.pathname).toBe(`/api/books/${created.id}`);

  const retrievedResponse = await request.get(`/api/books/${created.id}`);
  expect(retrievedResponse.status()).toBe(200);
  expect(await retrievedResponse.json()).toEqual(created);
});

for (const [description, invalidBook, invalidField] of [
  ["missing title", { author: "Synthetic author" }, "title"],
  ["blank title", { title: "   ", author: "Synthetic author" }, "title"],
  ["missing author", { title: "Synthetic title" }, "author"],
  ["blank author", { title: "Synthetic title", author: "   " }, "author"],
] as const) {
  test(`rejects a book with ${description}`, async ({ request }) => {
    const response = await request.post("/api/books", { data: invalidBook });
    expect(response.status()).toBe(400);
    expect((await response.json()).message).toContain(invalidField);
  });
}

test("returns 404 when retrieving an unknown book", async ({ request }) => {
  const response = await request.get(`/api/books/${unknownBookId}`);
  expect(response.status()).toBe(404);
});

test(
  "checks out an available book and preserves state after a repeated checkout",
  async ({ request }) => {
    const book = uniqueBook();
    const createdResponse = await request.post("/api/books", { data: book });
    expect(createdResponse.status()).toBe(201);
    const created = await createdResponse.json();

    const checkoutResponse = await request.post(
      `/api/books/${created.id}/checkout`,
    );
    expect(checkoutResponse.status()).toBe(200);
    expect((await checkoutResponse.json()).available).toBe(false);

    const repeatedCheckoutResponse = await request.post(
      `/api/books/${created.id}/checkout`,
    );
    expect(repeatedCheckoutResponse.status()).toBe(409);

    const currentResponse = await request.get(`/api/books/${created.id}`);
    expect(currentResponse.status()).toBe(200);
    expect((await currentResponse.json()).available).toBe(false);
  },
);

test(
  "returns a checked-out book and preserves state after a repeated return",
  async ({ request }) => {
    const book = uniqueBook();
    const createdResponse = await request.post("/api/books", { data: book });
    expect(createdResponse.status()).toBe(201);
    const created = await createdResponse.json();

    const checkoutResponse = await request.post(
      `/api/books/${created.id}/checkout`,
    );
    expect(checkoutResponse.status()).toBe(200);
    expect((await checkoutResponse.json()).available).toBe(false);

    const returnResponse = await request.post(`/api/books/${created.id}/return`);
    expect(returnResponse.status()).toBe(200);
    expect((await returnResponse.json()).available).toBe(true);

    const repeatedReturnResponse = await request.post(
      `/api/books/${created.id}/return`,
    );
    expect(repeatedReturnResponse.status()).toBe(409);

    const currentResponse = await request.get(`/api/books/${created.id}`);
    expect(currentResponse.status()).toBe(200);
    expect((await currentResponse.json()).available).toBe(true);
  },
);

test(
  "returns 404 when checking out or returning an unknown book",
  async ({ request }) => {
    const checkoutResponse = await request.post(
      `/api/books/${unknownBookId}/checkout`,
    );
    expect(checkoutResponse.status()).toBe(404);

    const returnResponse = await request.post(
      `/api/books/${unknownBookId}/return`,
    );
    expect(returnResponse.status()).toBe(404);
  },
);
