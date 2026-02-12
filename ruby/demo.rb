require "bundler/setup"
require_relative "native_lib"

strings = [
  "Crème Brûlée — Pro Chef's Spëcial!",
  "Häagen-Dazs® Vanilla Bean Ice Cream 14oz",
  "L'Oréal Paris Revitalift 1.7% Hyaluronic Acid Serum",
  "Fjällräven Kånken Classic Backpack — Ochre",
  "Zürich Airport (ZRH) → Genève (GVA) First Class",
]

strings.each do |s|
  puts "#{s}\n  → #{NativeLib.slug(s)}\n\n"
end
