const palettes = {
  Food: ["#f7d95f", "#9fcb67", "#1f2937"],
  Drinks: ["#020617", "#6b3418", "#d8b78d"],
  Snacks: ["#f5f1e8", "#6b7280", "#111827"],
  Electronics: ["#061827", "#275b77", "#020617"],
  "Personal Care": ["#dff4ea", "#66a891", "#3f5447"],
  Sports: ["#f8fafc", "#c2cabd", "#334155"],
};

export function ProductArt({ category }) {
  const [a, b, c] = palettes[category] ?? ["#e2e8f0", "#93c5fd", "#0f172a"];

  return (
    <div
      className="product-art"
      style={{
        "--accent-a": a,
        "--accent-b": b,
        "--accent-c": c,
      }}
    />
  );
}
