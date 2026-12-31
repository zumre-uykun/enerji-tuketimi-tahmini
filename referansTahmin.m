function [R1, R2] = referansTahmin(O, hedef)
% REFERANSTAHMIN  Hic ogrenmeyen iki basit tahmin.
%   Girdi : O - ozellik tablosu, hedef - tahmin edilecek satirlar (true/false)
%   Cikti : R1 - bir onceki saatin aynisi, R2 - dunku ayni saatin aynisi
%   Bir modelin ise yaradigini soylemek icin bunlari gecmesi gerekir.
%   Ders notu: dizi indeksleme (Uyg s.2)

    R1 = O.Once1(hedef);
    R2 = O.Once24(hedef);
end
