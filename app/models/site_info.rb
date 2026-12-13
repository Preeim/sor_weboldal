class SiteInfo
  attr_accessor :title, :welcome_heading, :description, :features, :ads

  def initialize(title:, welcome_heading:, description:, features:, ads:)
    @title = title
    @welcome_heading = welcome_heading
    @description = description
    @features = features
    @ads = ads
  end

  # Statikus oldalismertető és reklám adatok
  def self.default
    new(
      title: "Kézműves Sör Webshop és Receptmegosztó",
      welcome_heading: "Üdvözöljük a Kézműves Sörök és Házi Sörfőzők Platformján!",
      description: "Weboldalunk ötvözi a válogatott kézműves sörök webshopját egy közösségi receptmegosztó felülettel házi sörfőzők számára. Böngésszen a különleges IPA, Stout és Lager söreink között, vagy ossza meg saját sörfőzési receptjeit a közösséggel!",
      features: [
        "Webshop modul: Kézműves sörök szűrése típus, alkoholfok (ABV), keserűség (IBU) és ár szerint.",
        "Kosár és megrendelés: Egyszerű darabszám-módosítás, részletes megrendelés leadása, teszt fizetés és korábbi megrendelések nyomon követése.",
        "Recept Blog és Szerkesztő: Strukturált házi sörfőző receptek (maláták, komlók, cefrézési profil) megosztása és kommentelése."
      ],
      ads: [
        { title: "Házi Sörfőző Kezdőcsomag", text: "20 literes erjesztővödör + alapanyagok most 20% kedvezménnyel!" },
        { title: "Friss Komló Szállítmány", text: "Citra, Mosaic és Simcoe kompelletek érkeztek raktárra." },
        { title: "Hétvégi Sörkóstoló", text: "Kóstolja meg az új főzeteket pénteken 18:00-tól!" }
      ]
    )
  end
end
