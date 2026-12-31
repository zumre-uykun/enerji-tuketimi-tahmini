function [MAE, RMSE, MAPE, R2] = performansHesapla(gercek, tahmin)
% PERFORMANSHESAPLA  Gercek ve tahmin degerlerinden dort hata olcutu hesaplar.
%   Girdi : gercek, tahmin - ayni uzunlukta iki vektor
%   Cikti : MAE, RMSE (kW), MAPE (yuzde), R2
%   Ders notu: mean (Fonk s.23), abs (Uyg s.5), sqrt (Dongu s.16)

    gercek = gercek(:);                       % ikisini de sutun vektoru yap
    tahmin = tahmin(:);

    if length(gercek) ~= length(tahmin)
        error('Gercek ve tahmin ayni uzunlukta olmalidir.');
    end

    hata = gercek - tahmin;

    MAE  = mean(abs(hata));                   % ortalama kac kW yaniliyoruz
    RMSE = sqrt(mean(hata.^2));               % buyuk hatalari daha cok cezalandirir
    MAPE = 100 * mean(abs(hata) ./ abs(gercek));   % ortalama yuzde hata
    R2   = 1 - sum(hata.^2) / sum((gercek - mean(gercek)).^2);
end
