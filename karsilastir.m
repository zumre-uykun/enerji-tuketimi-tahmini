function [S, P] = karsilastir(O, B, hedef)
% KARSILASTIR  Iki referansi ve uc modeli ayni satirlarda dener.
%   Cikti : S - her satir bir yontem; sutunlar MAE, RMSE, MAPE, R2
%           P - her sutun bir yontemin tahminleri
%   Modeller her zaman yalnizca egitim bolumunden ogrenir.

    [R1, R2] = referansTahmin(O, hedef);
    M1 = modelProfil(B, B.egitim, hedef);
    M2 = modelRegresyon(B, B.egitim, hedef);
    M3 = modelGenis(B, B.egitim, hedef);

    P = [R1, R2, M1, M2, M3];
    S = zeros(5, 4);
    for k = 1:5
        [S(k, 1), S(k, 2), S(k, 3), S(k, 4)] = performansHesapla(B.y(hedef), P(:, k));
    end
end
