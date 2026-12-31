# Tetouan Şehrinde Saatlik Elektrik Tüketiminin Tahmini

CEN319 MATLAB Programlama final projesi, 16. Grup.

Fas'ın Tetouan şehrindeki üç dağıtım bölgesinin **bir sonraki saatteki** ortalama elektrik tüketimini, geçmiş tüketime ve hava durumuna bakarak tahmin ediyoruz. İki basit referansı ve üç modeli karşılaştırıp en iyisinin nerede ve neden yanıldığını inceliyoruz.

## Çalıştırma

1. Veri dosyasını `data/raw` klasörüne koyun (`data/raw/VERI.md` anlatıyor).
2. MATLAB'da bu klasörü **Current Folder** yapın.
3. Komut penceresine `main` yazın. Tablo ve grafikler `results` klasörüne kaydedilir.
4. Arayüz için `enerjiGUI` yazın.

`testEt` bütün dosyaları sırayla dener ve sorunlu olanı söyler. MATLAB R2020a veya yenisi yeterlidir, ek araç kutusu gerekmez.

## Yöntem

| Kod | Yöntem | Ne yapar |
|---|---|---|
| R1 | Önceki saat | Tahmin, bir saat önceki tüketimdir |
| R2 | Dünkü saat | Tahmin, dün aynı saatteki tüketimdir |
| M1 | Ortalama profil | Hafta içi/sonu ve saate göre eğitim ortalaması |
| M2 | Doğrusal regresyon | Geçmiş tüketim, hava ve hafta sonu bilgisinin ağırlıklı toplamı |
| M3 | Genişletilmiş regresyon | M2'ye saat sütunları ve sıcaklığın karesi eklenir |

Veri zaman sırasıyla bölünür: en eski %70 eğitim, sonraki %15 doğrulama, en yeni %15 test. Model doğrulama RMSE'sine göre seçilir, test bir kez kullanılır.

## Dosyalar ve sorumlular

| Dosya | Görevi | Sorumlu |
|---|---|---|
| `main.m` | Projeyi baştan sona çalıştırır | Ece |
| `veriYukle.m` | CSV'yi okur, sütunları denetler | Ece |
| `onIsle.m` | Temizler, saatlik ortalamaya çevirir | Ece |
| `modelRegresyon.m` | M2 | Ece |
| `ozellikCikar.m` | Takvim, geçmiş ve hava özellikleri | Dilruba |
| `kesifGrafik.m` | Eğitim verisinin grafikleri | Dilruba |
| `modelProfil.m` | M1 | Dilruba |
| `hataAnalizi.m` | Saat, gün, düzey ve en kötü 10 tahmin | Dilruba |
| `veriBol.m` | Zaman sırasıyla böler, ölçekler | Zümre |
| `referansTahmin.m` | R1 ve R2 | Zümre |
| `performansHesapla.m` | MAE, RMSE, MAPE, R² | Zümre |
| `modelGenis.m` | M3 | Zümre |
| `karsilastir.m`, `kontroller.m`, `yeniSekil.m`, `testEt.m`, `enerjiGUI.m` | Yardımcı dosyalar, denetimler ve arayüz | Ortak |

## Veri kaynağı

Salam, A., El Hibaoui, A. (2018). *Power Consumption of Tetouan City* [Veri seti]. UCI Machine Learning Repository. https://doi.org/10.24432/C5B034 (CC BY 4.0)

## Ekip

Ece İrem Şaş, Dilruba Tan, Zümre Uykun
