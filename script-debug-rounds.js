/**
 * Debug helper — shows the raw "round" label and basic info for every match
 * Highlightly returns, so we can see exactly how they're labeling games.
 *
 * Run it the exact same way as before:
 *   node debug-rounds.js
 * (your HIGHLIGHTLY_KEY is already set from before, no need to set it again
 * if you're still in the same PowerShell window)
 */

const BASE_URL = "https://american-football.highlightly.net";
const API_KEY = process.env.HIGHLIGHTLY_KEY;

if (!API_KEY) {
  console.error("Missing API key. Run: $env:HIGHLIGHTLY_KEY = \"your_key\"  first, then try again.");
  process.exit(1);
}

async function main() {
  const url = `${BASE_URL}/matches?league=NFL&season=2026&limit=100&offset=0`;
  const res = await fetch(url, {
    headers: { "x-rapidapi-key": API_KEY }
  });

  if (!res.ok) {
    console.error(`Request failed: ${res.status}`);
    console.error(await res.text());
    process.exit(1);
  }

  const page = await res.json();
  console.log("Total matches reported:", page.pagination?.totalCount);
  console.log("");
  console.log("Here's what each match actually looks like:");
  console.log("");

  (page.data || []).forEach((m, i) => {
    console.log(`Match ${i + 1}:`);
    console.log("  round:", JSON.stringify(m.round));
    console.log("  date:", m.date);
    console.log("  home:", m.homeTeam?.displayName);
    console.log("  away:", m.awayTeam?.displayName);
    console.log("");
  });
}

main().catch(err => {
  console.error("Failed:", err.message);
  process.exit(1);
});
