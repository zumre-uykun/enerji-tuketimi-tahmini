function [H, ozet] = onIsle(V)
% ONISLE  On dakikalik kayitlari temizler ve saatlik ortalamaya cevirir.
%   Girdi : V - veriYukle'nin tablosu
%   Cikti : H - saatlik tablo (SaatNo, Zaman, hava sutunlari, Bolge1-3)
%           ozet - her adimin sayilari (rapordaki on isleme tablosu)
%   Ders notu: mean, std (Fonk s.23), groupsummary (Dosya s.37), floor (Uyg s.4)

    X = [V.Sicaklik, V.Nem, V.Ruzgar, V.GenelIsinim, V.YayilIsinim, ...
         V.Bolge1, V.Bolge2, V.Bolge3];
    t = V.Zaman;
    ozet.okunan = size(X, 1);

    % 1) Eksik degerli satirlari sil
    eksik = any(isnan(X), 2);
    ozet.eksik = sum(eksik);
    X = X(~eksik, :);
    t = t(~eksik);

    % 2) Sira ve tekrar: ardisik iki kaydin arasi 600 saniye olmali
    baslangic = datetime(2017, 1, 1);             % 1 Ocak 2017 pazar, saat 00:00
    saniye = round(seconds(t - baslangic));
    if saniye(1) ~= 0
        error('Ilk kayit 1 Ocak 2017 00:00 olmali.');
    end
    [saniye, sira] = unique(saniye);              % siralar ve tekrarlari atar
    ozet.tekrar = length(t) - length(sira);
    X = X(sira, :);
    ozet.bosluk = sum(diff(saniye) ~= 600);

    % 3) Aykiri deger: ortalamadan 3 standart sapma uzak olanlari say, silme
    tuketim = X(:, 6:8);
    z = (tuketim - mean(tuketim)) ./ std(tuketim);
    ozet.aykiri = sum(abs(z) > 3);                % her bolge icin bir sayi

    % 4) Saatlik ortalama
    saatNo = floor(saniye / 3600);
    [M, SaatNo] = groupsummary(X, saatNo, 'mean');
    ozet.saat = length(SaatNo);
    ozet.eksikSaat = SaatNo(end) - SaatNo(1) + 1 - length(SaatNo);

    Zaman = baslangic + hours(SaatNo);
    Sicaklik = M(:, 1);    Nem = M(:, 2);          Ruzgar = M(:, 3);
    GenelIsinim = M(:, 4); YayilIsinim = M(:, 5);
    Bolge1 = M(:, 6);      Bolge2 = M(:, 7);       Bolge3 = M(:, 8);
    H = table(SaatNo, Zaman, Sicaklik, Nem, Ruzgar, GenelIsinim, YayilIsinim, ...
              Bolge1, Bolge2, Bolge3);
end
