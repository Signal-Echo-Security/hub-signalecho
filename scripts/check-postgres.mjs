// A separate native client shares only the disposable database's loopback network.
import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { randomUUID } from "node:crypto";
import { writeFileSync } from "node:fs";
import { setTimeout as sleep } from "node:timers/promises";
import { promisify } from "node:util";

const origin = "http://127.0.0.1:8080";
const started = Date.parse(process.argv[2]);
assert.ok(Number.isFinite(started) && started <= Date.now(), "Missing or invalid container start time");

// Match the intranet startup budget of 24 attempts at five-second intervals.
const deadline = started + 120_000;
async function checkStartup() {
  while (Date.now() < deadline) {
    try {
      const response = await fetch(origin + "/healthz", {
        redirect: "error", signal: AbortSignal.timeout(1000),
      });
      if (response.ok && (await response.json()).status === "ok") {
        const elapsed = Date.now() - started;
        if (elapsed < 120_000) {
          console.log("Native " + process.arch + " startup in " + elapsed + " ms");
          return;
        }
      }
    } catch (error) {
      if (error.cause?.code !== "ECONNREFUSED" && error.name !== "TimeoutError") throw error;
    }
    await sleep(500);
  }
  assert.fail("The server missed the 120 second startup budget");
}

async function request(path, init, status = 200) {
  const response = await fetch(origin + path, {
    ...init, redirect: "error", signal: AbortSignal.timeout(5000),
  });
  assert.equal(response.status, status, path);
  return response;
}

await checkStartup();
assert.deepEqual(await (await request("/readyz")).json(), { status: "ok" });
assert.match(await (await request("/")).text(), /<html/);

const submission = {
  id: randomUUID(), kind: "delivery", summary: "A parcel message asked for an unexpected fee.",
};
async function submit() {
  const response = await request("/v1/community/submissions", {
    method: "POST", headers: { "content-type": "application/json" },
    body: JSON.stringify(submission),
  }, 202);
  await response.arrayBuffer();
}
const alerts = async () => (await request("/v1/community/alerts")).json();

await submit();
await submit();
assert.deepEqual(await alerts(), []);

const summary = "Check any extra delivery fee with the carrier.";
const file = "/tmp/reviewed-summary";
writeFileSync(file, summary, { flag: "wx" });
// Keep the event loop responsive to connection expiry while the CLI runs.
await promisify(execFile)(process.execPath, [
  "--require=./.pnp.cjs", "--loader=./.pnp.loader.mjs",
  "dist/framework/moderate.js", "publish", submission.id, file,
], { timeout: 45_000 });

await submit();
const published = await alerts();
assert.equal(published.length, 1);
const { publishedAt, ...fields } = published[0];
assert.ok(Number.isFinite(Date.parse(publishedAt)));
assert.deepEqual(fields, { ...submission, summary });
console.log("Readiness, web, pending privacy, moderation and idempotent retry passed.");
