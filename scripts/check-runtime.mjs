// Fed to the image's Node entrypoint by check-image.sh. All data is synthetic.
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { access } from "node:fs/promises";
import { createApp } from "./dist/framework/main.js";
import { COMMUNITY_STORE } from "./dist/application/community.js";

assert.equal(process.getuid(), 1000);
assert.equal(process.env.PORT, "8080");
assert.equal(process.env.SIGNAL_ECHO_WEB_DIST, "/workspace/web");
await access("dist/framework/start.js");
await access("dist/framework/project-alerts.js");
await access("migrations/001-community.sql");
await access("/usr/share/licenses/signal-echo/LICENSE");

const origin = "http://127.0.0.1:8080";
const app = await createApp(":memory:");
async function request(path, init, status = 200) {
  const response = await fetch(origin + path, {
    ...init, redirect: "error", signal: AbortSignal.timeout(10000),
  });
  assert.equal(response.status, status, path);
  return response;
}

try {
  app.useStaticAssets(process.env.SIGNAL_ECHO_WEB_DIST);
  await app.listen(8080, "127.0.0.1");
  for (const path of ["/healthz", "/readyz"]) {
    assert.deepEqual(await (await request(path)).json(), { status: "ok" });
  }
  const html = await (await request("/")).text();
  const assets = [...html.matchAll(/(?:src|href)="(\/assets\/[\w.-]+\.(?:js|css))"/g)];
  for (const extension of [".js", ".css"]) {
    assert.ok(assets.some(([, path]) => path.endsWith(extension)), "Missing " + extension);
  }
  for (const [, path] of assets) {
    const asset = await request(path);
    assert.match(asset.headers.get("content-type") ?? "", path.endsWith(".js") ? /javascript/ : /text\/css/);
    assert.ok((await asset.arrayBuffer()).byteLength > 0);
  }

  const submission = {
    id: randomUUID(), kind: "delivery", summary: "A parcel message asked for an unexpected fee.",
  };
  const submit = () => request("/v1/community/submissions", {
    method: "POST", headers: { "content-type": "application/json" },
    body: JSON.stringify(submission),
  }, 202);
  const alerts = async () => (await request("/v1/community/alerts")).json();
  const store = app.get(COMMUNITY_STORE);
  await submit();
  await submit();
  assert.deepEqual(await store.pending(), [submission]);
  assert.deepEqual(await alerts(), []);

  const summary = "Check any extra delivery fee with the carrier.";
  assert.equal(await store.publish(submission.id, summary), true);
  await submit();
  assert.deepEqual(await store.pending(), []);
  const published = await alerts();
  assert.equal(published.length, 1);
  const { publishedAt, ...fields } = published[0];
  assert.ok(Number.isFinite(Date.parse(publishedAt)));
  assert.deepEqual(fields, { ...submission, summary });
} finally {
  await app.close();
}
