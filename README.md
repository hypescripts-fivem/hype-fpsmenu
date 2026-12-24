# hype-fpsmenu

Oyuncunun FPS'ini canlı gördüğü, performans ve görüntü ayarlarını yalnızca kendi oyunu için değiştirdiği menü. Framework gerektirmez.

## Kurulum
1. `ox_lib` bu resource'tan önce başlamalı.
2. `web/dist` klasörü yoksa `web` içinde `pnpm install` ve `pnpm build` çalıştır.
3. `server.cfg` dosyasına `ensure hype-fpsmenu` ekle (`ensure [hype]` varsa gerekmez).

## Kullanım
| Komut | İşlev |
| --- | --- |
| `/fps` | Menüyü açar, ESC kapatır |
| `/fpscounter` | FPS ve ping sayacını açar veya kapatır, seçim hatırlanır |

FPS 15 saniye boyunca 50'nin altında kalırsa oyuncuya oturumda bir kez "En yüksek FPS" ayarı önerilir. Varsayılan tuşlar O (geç) ve U (şimdi değil).
Oyuncu tuşları Ayarlar > Tuş Atamaları > FiveM bölümünden değiştirebilir.

## Ayarlar (`config/config.lua`)
| Ayar | Açıklama |
| --- | --- |
| `Commands` | Menü (`Menu`) ve sayaç (`Counter`) komutlarının adı ve sohbette görünen açıklaması. `Menu.Key` menü için isteğe bağlı tuştur, örneğin `'F7'`. |
| `CounterDefault` | Sayaç yeni oyuncularda açık mı |
| `PrimaryColor` | Ana renk. Geçersiz değerde varsayılan sarı kullanılır. |
| `DefaultPreset` | Yeni oyuncuların hazır ayarı. `'best'` oyunda hiçbir şeyi değiştirmez. |
| `CleanupMinutes` | Bellek temizliğinin aralığı |
| `Warning` | Düşük FPS uyarısının eşiği, süresi ve tuşları |
| `Presets` | Hazır ayarların değerleri |

Renk filtresi ve güneş parlamasının değerleri `config/visuals.lua`, trafik scriptleri `config/density.lua` dosyasındadır.

## Diğer scriptlerle çalışma
- Saat ve hava menüde yoktur, onları yalnızca sunucunun hava scripti belirler.
- Trafik ve yaya sayısını yöneten script otomatik tanınır:

| Sunucu | Kullanılan script |
| --- | --- |
| QBox | `qbx_density` |
| QBCore | `qb-smallresources` (`DecorSet` export'u) |
| ESX | `es_extended` (`esx:populationDensity` state'i, yalnızca oyuncunun kendi oyununda değişir) |
| Diğer | Yoksa menü değerleri doğrudan oyuna uygular |

- Başka bir trafik scripti kullanıyorsan `config/density.lua` dosyasına ekle. Eklenmeyen bir script aynı değerleri her karede yazıyorsa menüdeki trafik ve yaya ayarı etkisiz kalabilir.
- `esx:populationDensity` desteği olmayan eski ESX sürümlerinde de aynı çakışma olabilir.

## Bilinmesi gerekenler
- Trafik ve yayalar azaldığında NPC isteyen işler (soygun, satış gibi) için çevrede daha az kişi bulunur. "Patates PC" ikisini de sıfırlar; istemezsen `Presets` içinden yükselt.
- NPC'leri oyuncuların oyunu oluşturduğu için, ayarı düşük bir oyuncunun yanındakiler de daha az NPC görebilir.
- Kan ve mermi izlerini hiçbir hazır ayar kapatmaz, oyuncu isterse kendisi kapatır.
- Trafik ayarı yakındaki diğer oyuncuların araçlarını gizlemez.
- "Kan ve mermi izleri" kapalıyken decal kullanan diğer scriptlerin çizimleri de görünmez.
- Hazır ayarların altındaki FPS, oyuncunun o ayarda ölçülen kendi ortalamasıdır. Ölçüm yaklaşık 35 saniye sürer.

## Testler
Resource klasöründe `lua tests/settings_test.lua` (aynı şekilde `monitor`, `effects`, `density`, `main`, `server`), `web` klasöründe `pnpm test`.
Tarayıcı önizlemesi: `pnpm dev`, ardından `?view=game` veya `?tab=graphics&lang=tr&color=1E3A8A`.
