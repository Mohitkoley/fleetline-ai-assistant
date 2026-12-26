import { test } from "node:test";
import assert from "node:assert/strict";
import { fleetTools, findTrip, selectedTrip, TRIPS } from "./fleet";

test("tool exposes only the read-only status capability", async () => {
  assert.deepEqual((await fleetTools.listTools()).map(t => t.name), ["get_trip_status"]);
});
test("returns delayed trip and explicitly marks snapshot provenance", async () => {
  const parsed = JSON.parse(await fleetTools.callTool("get_trip_status", { tripId: " fl-2042 " }));
  assert.equal(parsed.status, "Delayed");
  assert.equal(parsed.etaMinutes, 35);
  assert.equal(parsed.liveTracking, false);
});
test("distinguishes completed trip from unknown ID", async () => {
  assert.equal(JSON.parse(await fleetTools.callTool("get_trip_status", { tripId: "FL-2043" })).etaMinutes, 0);
  assert.equal(JSON.parse(await fleetTools.callTool("get_trip_status", { tripId: "FL-9999" })).error, "not_found");
});
test("rejects malformed and non-string arguments", async () => {
  for (const tripId of ["", "DROP TABLE trips", 2041, null]) {
    assert.equal(JSON.parse(await fleetTools.callTool("get_trip_status", { tripId })).error, "invalid_trip_id");
  }
});
test("rejects write and unknown tools", async () => {
  await assert.rejects(() => fleetTools.callTool("cancel_trip", { tripId: "FL-2041" }));
});
test("deep-linked trip is resolved or safely defaults", () => {
  assert.equal(selectedTrip(new URL("https://example.com/?trip=FL-2042")).id, "FL-2042");
  assert.equal(selectedTrip(new URL("https://example.com/?trip=unknown")).id, TRIPS[0].id);
  assert.equal(findTrip(null), undefined);
});
