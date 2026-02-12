require "bundler/setup"
require_relative "native_lib"
require "active_support/core_ext/string/inflections"
require "benchmark/ips"

# --- Test data: realistic product titles with Unicode ---

STRINGS = [
  "Crème Brûlée — Pro Chef's Spëcial!",
  "Häagen-Dazs® Vanilla Bean Ice Cream 14oz",
  "Nestlé® Toll House® Chocolate Chip Cookies",
  "Über Eats: Order Food & More (App Store)",
  "Samsung 65\" QLED 4K Smart TV — 2025 Model",
  "Levi's® 501® Original Fit Jeans — Men's",
  "L'Oréal Paris Revitalift 1.7% Hyaluronic Acid Serum",
  "Moët & Chandon Impérial Brut Champagne 750ml",
  "Beyoncé — RENAISSANCE (Deluxe Edition)",
  "The North Face® Women's Nuptse Jacket — Gardenia White",
  "Jalapeño & Habañero Hot Sauce — Extra Picante!",
  "Pikachu V (Full Art) — Pokémon TCG",
  "Fjällräven Kånken Classic Backpack — Ochre",
  "Rogue One: A Star Wars Story (Blu-ray™ + DVD)",
  "Apérol Spritz Kit — Prosecco, Apérol & Soda",
  "MAC Studio Fix Fluid SPF 15 Foundation — NC42",
  "Dyson V15 Detect™ Absolute Vacuum",
  "Café du Monde Original French Market Coffee",
  "Haribo Goldbären (Gold Bears) Gummy Candy 200g",
  "Zürich Airport (ZRH) → Genève (GVA) First Class",
].freeze

TEST_DATA = (STRINGS * 10).freeze

# --- Correctness check ---

puts "=== Correctness Check ==="
STRINGS.each do |s|
  ruby_result = s.parameterize
  ffi_result = NativeLib.slug(s)
  match = ruby_result == ffi_result ? "OK" : "MISMATCH"
  puts "  [#{match}] #{s}"
  if ruby_result != ffi_result
    puts "    Ruby: #{ruby_result}"
    puts "    FFI:  #{ffi_result}"
  end
end
puts

# --- Benchmark ---

puts "=== Benchmark: #{TEST_DATA.size} strings per iteration ==="
puts

report = Benchmark.ips do |x|
  x.config(warmup: 2, time: 5)

  x.report("ActiveSupport parameterize") do
    TEST_DATA.each { |s| s.parameterize }
  end

  x.report("C# NativeAOT FFI (per-string)") do
    TEST_DATA.each { |s| NativeLib.slug(s) }
  end

  x.report("C# NativeAOT FFI (batch)") do
    NativeLib.slug_batch(TEST_DATA)
  end
end

baseline = report.entries.find { |e| e.label == "ActiveSupport parameterize" }
puts
puts "Comparison (Ruby as baseline):"
puts "  %-40s %10.1f i/s" % [baseline.label, baseline.stats.central_tendency]
report.entries.reject { |e| e == baseline }.sort_by { |e| -e.stats.central_tendency }.each do |entry|
  speedup = entry.stats.central_tendency / baseline.stats.central_tendency
  puts "  %-40s %10.1f i/s - %.2fx faster" % [entry.label, entry.stats.central_tendency, speedup]
end
