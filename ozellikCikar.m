function O = ozellikCikar(H, bolge)
% OZELLIKCIKAR  Bir bolge icin modelin girdilerini hazirlar.
%   Girdi : H - saatlik tablo, bolge - 1, 2 veya 3
%   Cikti : O - her satiri bir hedef saat olan tablo
%   Kural : Hedef saatin kendi havasi ve tuketimi girdi olamaz, cunku tahmin
%           aninda bilinmez. Hava, son bilinen saatten (bir onceki) alinir.
%   Ders notu: mod (Dongu s.31), floor ve dizi indeksi (Uyg s.2-4)

    tumu = [H.Bolge1, H.Bolge2, H.Bolge3];
    y = tumu(:, bolge);
    s = H.SaatNo;
    N = length(y);

    satir = (169:N)';                       % ilk 168 saatin gecen haftasi yok
    % Saat atlanmissa "24 satir once", "24 saat once" demek degildir: denetle
    uygun = s(satir) - s(satir-1)   == 1  & ...
            s(satir) - s(satir-24)  == 24 & ...
            s(satir) - s(satir-168) == 168;
    satir = satir(uygun);

    Ort24 = zeros(length(satir), 1);
    for k = 1:length(satir)
        Ort24(k) = mean(y(satir(k)-24 : satir(k)-1));   % son 24 saatin ortalamasi
    end

    SaatNo    = s(satir);
    Zaman     = H.Zaman(satir);
    Hedef     = y(satir);
    Saat      = mod(SaatNo, 24);
    Gun       = mod(floor(SaatNo / 24), 7);             % 0 = Pazar, 6 = Cumartesi
    HaftaSonu = double(Gun == 0 | Gun == 6);
    Once1     = y(satir - 1);
    Once24    = y(satir - 24);
    Once168   = y(satir - 168);
    Sicaklik    = H.Sicaklik(satir - 1);
    Nem         = H.Nem(satir - 1);
    Ruzgar      = H.Ruzgar(satir - 1);
    GenelIsinim = H.GenelIsinim(satir - 1);
    YayilIsinim = H.YayilIsinim(satir - 1);

    O = table(SaatNo, Zaman, Hedef, Saat, Gun, HaftaSonu, Once1, Once24, Once168, ...
              Ort24, Sicaklik, Nem, Ruzgar, GenelIsinim, YayilIsinim);
end
