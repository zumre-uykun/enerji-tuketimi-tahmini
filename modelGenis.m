function [tahmin, b] = modelGenis(B, egitim, hedef)
% MODELGENIS  M3: genisletilmis regresyon.
%   M2'nin sutunlarina iki sey ekler:
%     - hedef saat icin 23 adet 0/1 sutunu (her saatin kendi duzeltmesi olur)
%     - sicakligin karesi (cok soguk ve cok sicakta tuketim artabilir)
%   Neden 24 degil 23? 24'unun toplami birler sutununu verir, X'*X'in tersi alinamaz.
%   Ders notu: for (Dongu s.12-22), .^ (Uyg s.2), sol bolme (Giris s.26)

    n = length(B.y);
    saatler = zeros(n, 23);
    for s = 1:23                         % saat 0 karsilastirma noktasi
        saatler(:, s) = double(B.saat == s);
    end
    sicaklik = B.X(:, 5);

    X = [ones(n, 1), B.X, B.haftaSonu, saatler, sicaklik.^2];
    b = X(egitim, :) \ B.y(egitim);
    tahmin = X(hedef, :) * b;
end
