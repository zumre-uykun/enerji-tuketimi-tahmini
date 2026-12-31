function [tahmin, b] = modelRegresyon(B, egitim, hedef, sutunlar)
% MODELREGRESYON  M2: dogrusal regresyon (en kucuk kareler).
%   Girdi : B - veriBol ciktisi, egitim ve hedef - satir secimleri
%           sutunlar - istege bagli, B.X'ten kullanilacak sutunlar (yoksa hepsi)
%   Cikti : tahmin, b - ogrenilen agirliklar (ilki sabit terim)
%   Ders notu: ones (Giris s.35), sol bolme (Giris s.26), nargin

    if nargin < 4
        sutunlar = 1:size(B.X, 2);
    end
    birler = ones(size(B.X, 1), 1);
    X = [birler, B.X(:, sutunlar), B.haftaSonu];

    b = X(egitim, :) \ B.y(egitim);     % inv(X'*X)*X'*y ile ayni sonuc
    tahmin = X(hedef, :) * b;
end
