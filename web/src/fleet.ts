import type { ToolDefinition, ToolSource } from "@tensorpass/aiconnect";
import fixture from "./trips.json";

export type Trip = {
  id: string; origin: string; destination: string; status: string;
  etaMinutes: number; distanceKm: number; note: string;
};
export const TRIPS: readonly Trip[] = Object.freeze(fixture.map(t => Object.freeze(t)));
export function findTrip(id: unknown): Trip | undefined {
  if (typeof id !== "string") return undefined;
  const normalized = id.trim().toUpperCase();
  return TRIPS.find(t => t.id === normalized);
}
const definitions: ToolDefinition[] = [
  {
    name: "get_trip_status",
    description: "Read the status, remaining ETA, distance, and latest checkpoint for one fictional fleet trip. Call this before answering a question about a trip.",
    inputSchema: {
      type: "object",
      properties: { tripId: { type: "string", description: "Trip ID, e.g. FL-2041" } },
      required: ["tripId"],
      additionalProperties: false
    }
  }
];

export const fleetTools = {
  async listTools() { return definitions; },
  async callTool(name, args) {
    if (name !== "get_trip_status") throw new Error("Unknown read-only tool");
    if (!args || typeof args.tripId !== "string" || !/^FL-\d{4}$/i.test(args.tripId.trim())) {
      return JSON.stringify({ error: "invalid_trip_id", message: "Use a trip ID such as FL-2041." });
    }
    const trip = findTrip(args.tripId);
    if (!trip) return JSON.stringify({ error: "not_found", message: "No matching demo trip." });
    return JSON.stringify({ ...trip, dataSource: "fictional local snapshot", liveTracking: false });
  }
} satisfies ToolSource;

export function selectedTrip(url: URL): Trip {
  return findTrip(url.searchParams.get("trip")) ?? TRIPS[0]!;
}
