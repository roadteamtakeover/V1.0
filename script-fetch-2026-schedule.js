/**
 * Fetches the full 2026 NFL regular season schedule from Highlightly
 * and writes it to nfl-2026-schedule.json.
 *
 * Setup:
 *   1. Get a free API key at https://highlightly.net/login (100 req/day, no card needed)
 *   2. Run:  HIGHLIGHTLY_KEY=your_key_here node fetch-2026-schedule.js
 *
 * This uses ~3 requests total (well under the free daily limit).
 */

const BASE_URL = "https://american-football.highlightly.net";
const API_KEY = process.env.HIGHLIGHTLY_KEY;

if (!API_KEY) {
  console.error("Missing API key. Run with: HIGHLIGHTLY_KEY=your_key node fetch-2026-schedule.js");
  process.exit(1);
}

async function fetchPage(offset) {
  const url = `${BASE_URL}/matches?league=NFL&season=2026&limit=100&offset=${offset}`;
  const res = await fetch(url, {
    headers: { "x-rapidapi-key": API_KEY }
  });
  if (!res.ok) {
    throw new Error(`Request failed: ${res.status} ${await res.text()}`);
  }
  return res.json();
}

function extractWeek(roundStr) {
  const match = /(\d+)/.exec(roundStr || "");
  return match ? parseInt(match[1], 10) : null;
}

async function main() {
  let offset = 0;
  let all = [];
  let totalCount = Infinity;

  while (offset < totalCount) {
    const page = await fetchPage(offset);
    all = all.concat(page.data || []);
    totalCount = page.pagination?.totalCount ?? all.length;
    offset += page.pagination?.limit ?? 100;
    console.log(`Fetched ${all.length} / ${totalCount} matches...`);
  }

  // Keep only actual regular-season games, drop preseason/playoffs
  const regularSeason = all.filter(m =>
    (m.round || "").toLowerCase().includes("regular")
  );

  const cleaned = regularSeason.map(m => ({
    week: extractWeek(m.round),
    date: m.date,
    homeTeam: m.homeTeam.displayName,
    homeAbbr: m.homeTeam.abbreviation,
    awayTeam: m.awayTeam.displayName,
    awayAbbr: m.awayTeam.abbreviation
  })).sort((a, b) => (a.week ?? 0) - (b.week ?? 0));

  const fs = require("fs");
  fs.writeFileSync("nfl-2026-schedule.json", JSON.stringify(cleaned, null, 2));
  console.log(`\nDone. Wrote ${cleaned.length} regular season games to nfl-2026-schedule.json`);
}

main().catch(err => {
  console.error("Failed:", err.message);
  process.exit(1);
});
