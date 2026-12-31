function tahmin = modelProfil(B, egitim, hedef)
% MODELPROFIL  M1: gun turu ve saate gore ortalama tuketim.
%   Girdi : B - veriBol ciktisi, egitim ve hedef - satir secimleri
%   Cikti : tahmin - hedef satirlarin tahmini
%   Hafta ici/sonu (2) x saat (24) = 48 grup. Hava ve gecmis bilinmez.
%   Ders notu: ic ice for (Dongu s.12-22), mean (Fonk s.23)

    profil = zeros(2, 24);
    for g = 0:1
        for s = 0:23
            profil(g+1, s+1) = mean(B.y(egitim & B.haftaSonu == g & B.saat == s));
        end
    end

    satir = find(hedef);
    tahmin = zeros(length(satir), 1);
    for k = 1:length(satir)
        r = satir(k);
        tahmin(k) = profil(B.haftaSonu(r) + 1, B.saat(r) + 1);
    end
end
