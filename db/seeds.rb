# Kezdeti adatok a Kézműves Sör Webshop és Receptmegosztó alkalmazáshoz
# Futtatás: bundle exec rails db:seed (vagy bundle exec rails db:reset)

puts "Kezdeti adatok betöltése..."

# 1. Felhasználók (minden seed felhasználó jelszava: "titok")
admin = User.find_or_create_by!(username: "admin") do |u|
  u.email = "admin@sorweboldal.hu"
  u.password = "titok"
  u.password_confirmation = "titok"
  u.role = :admin
  u.shipping_address = "1117 Budapest, Magyar tudósok körútja 2."
end

gabor = User.find_or_create_by!(username: "sorfozo_gabor") do |u|
  u.email = "gabor@sorweboldal.hu"
  u.password = "titok"
  u.password_confirmation = "titok"
  u.role = :registered
  u.shipping_address = "1117 Budapest, Magyar tudósok körútja 2."
end

komlo_mester = User.find_or_create_by!(username: "komlo_mester") do |u|
  u.email = "komlo@sorweboldal.hu"
  u.password = "titok"
  u.password_confirmation = "titok"
  u.role = :registered
  u.shipping_address = "1051 Budapest, Bajcsy-Zsilinszky út 18."
end

stout_kiraly = User.find_or_create_by!(username: "stout_kiraly") do |u|
  u.email = "stout@sorweboldal.hu"
  u.password = "titok"
  u.password_confirmation = "titok"
  u.role = :registered
  u.shipping_address = "6720 Szeged, Kárász utca 10."
end

# 2. Webshop termékek (kézműves sörök)
product_data = [
  { name: "Ködös Hajnal IPA", style: "IPA", abv: 6.5, ibu: 58, price: 1290 },
  { name: "Éjféli Bársony Stout", style: "Stout", abv: 7.2, ibu: 42, price: 1450 },
  { name: "Aranyászok Pilzeni", style: "Lager", abv: 4.8, ibu: 24, price: 890 },
  { name: "Komlóvihar APA", style: "APA", abv: 5.4, ibu: 45, price: 1190 },
  { name: "Belga Búzafelhő", style: "Búzasör", abv: 5.0, ibu: 16, price: 1090 },
  { name: "Füstös Kikötő Porter", style: "Porter", abv: 6.8, ibu: 38, price: 1390 }
]

products = product_data.map do |attrs|
  Product.find_or_create_by!(name: attrs[:name]) do |p|
    p.style = attrs[:style]
    p.abv = attrs[:abv]
    p.ibu = attrs[:ibu]
    p.price = attrs[:price]
  end
end

# 3. Házi sörfőző receptek és kommentek
ipa_recipe = Recipe.find_or_create_by!(name: "Balatoni Citrus IPA") do |r|
  r.user = gabor
  r.style = "American IPA"
  r.batch_size = 20
  r.og = "1.062"
  r.fg = "1.012"
  r.malts = "Pale Ale maláta (5.0 kg), CaraPils (0.4 kg)"
  r.hops = "Citra (30 g - 60 perc), Mosaic (50 g - 5 perc), Citra hidegkomló (50 g)"
  r.yeast = "SafAle US-05 (1 csomag)"
  r.additives = "Ír moszat (5 g - utolsó 10 percben)"
  r.mash_profile = "66 °C / 60 perc, majd 76 °C / 10 perc"
  r.boil_time = "60 perc"
  r.fermentation_temp = "19 °C (14 nap)"
  r.description = "Frissítő, trópusi gyümölcsös és citrusos házi IPA recept kezdőknek és haladóknak egyaránt."
end

stout_recipe = Recipe.find_or_create_by!(name: "Házi Kávés Oatmeal Stout") do |r|
  r.user = stout_kiraly
  r.style = "Oatmeal Stout"
  r.batch_size = 20
  r.og = "1.058"
  r.fg = "1.016"
  r.malts = "Maris Otter (4.2 kg), Zabpehely (0.5 kg), Pörkölt árpa (0.35 kg), Csokoládé maláta (0.25 kg)"
  r.hops = "East Kent Goldings (40 g - 60 perc)"
  r.yeast = "SafAle S-04 (1 csomag)"
  r.additives = "Durvára tört szemes kávé (60 g - érleléskor), Laktóz (0.2 kg)"
  r.mash_profile = "68 °C / 60 perc"
  r.boil_time = "60 perc"
  r.fermentation_temp = "18 °C (14 nap)"
  r.description = "Krémes habú, étcsokoládés és pörkölt kávés jegyekkel rendelkező sötét téli sör."
end

if ipa_recipe.comments.empty?
  Comment.create!(
    recipe: ipa_recipe,
    user: komlo_mester,
    rating: 5,
    text: "Nagyon jó arányok, a Citra-Mosaic párosítás remekül működött!"
  )
  Comment.create!(
    recipe: ipa_recipe,
    user: stout_kiraly,
    rating: 4,
    text: "Első főzetem volt ezzel a recepttel, tiszta és illatos lett."
  )
end

if stout_recipe.comments.empty?
  Comment.create!(
    recipe: stout_recipe,
    user: gabor,
    rating: 5,
    text: "Téli estékre tökéletes, a zabpehelytől igazán selymes lett!"
  )
end

# 4. Kosártételek a teszt felhasználóhoz (sorfozo_gabor)
if gabor.cart_items.empty?
  CartItem.create!(user: gabor, product: products[0], quantity: 2)
  CartItem.create!(user: gabor, product: products[1], quantity: 1)
  CartItem.create!(user: gabor, product: products[2], quantity: 3)
end

# 5. Korábbi megrendelések (Order + OrderItem)
unless Order.exists?(order_number: "SOR-2026-0014")
  order1 = Order.create!(
    user: gabor,
    order_number: "SOR-2026-0014",
    customer_name: gabor.username,
    email: gabor.email,
    shipping_address: "1117 Budapest, Magyar tudósok körútja 2.",
    billing_address: "1117 Budapest, Magyar tudósok körútja 2.",
    payment_method: "Bankkártyás teszt fizetés",
    status: "Kiszállítva",
    note: "Kérem a kapucsengőnél a 12-est nyomni."
  )
  OrderItem.create!(order: order1, product: products[0], quantity: 2, unit_price: products[0].price)
  OrderItem.create!(order: order1, product: products[3], quantity: 2, unit_price: products[3].price)
end

unless Order.exists?(order_number: "SOR-2026-0009")
  order2 = Order.create!(
    user: gabor,
    order_number: "SOR-2026-0009",
    customer_name: gabor.username,
    email: gabor.email,
    shipping_address: "1117 Budapest, Magyar tudósok körútja 2.",
    billing_address: "1117 Budapest, Magyar tudósok körútja 2.",
    payment_method: "Utánvét (+490 Ft)",
    status: "Kiszállítva",
    note: ""
  )
  OrderItem.create!(order: order2, product: products[1], quantity: 3, unit_price: products[1].price)
  OrderItem.create!(order: order2, product: products[5], quantity: 1, unit_price: products[5].price)
end

unless Order.exists?(order_number: "SOR-2026-0003")
  order3 = Order.create!(
    user: gabor,
    order_number: "SOR-2026-0003",
    customer_name: gabor.username,
    email: gabor.email,
    shipping_address: "1051 Budapest, Bajcsy-Zsilinszky út 18.",
    billing_address: "1117 Budapest, Magyar tudósok körútja 2.",
    payment_method: "Banki átutalás",
    status: "Feldolgozás alatt",
    note: "Hétköznap 16 óra után kézbesíthető."
  )
  OrderItem.create!(order: order3, product: products[2], quantity: 4, unit_price: products[2].price)
  OrderItem.create!(order: order3, product: products[4], quantity: 2, unit_price: products[4].price)
end

puts "Kész! Felhasználók: #{User.count}, Termékek: #{Product.count}, Receptek: #{Recipe.count}, Kommentek: #{Comment.count}, Kosártételek: #{CartItem.count}, Megrendelések: #{Order.count}."
