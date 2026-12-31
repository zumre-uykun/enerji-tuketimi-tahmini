function B = veriBol(O)
% VERIBOL  Veriyi zaman sirasiyla boler, sonra olcekler.
%   Girdi : O - ozellik tablosu (eskiden yeniye sirali)
%   Cikti : B.egitim, B.dogrulama, B.test - satirlari secen true/false vektorler
%           B.y - hedef, B.X - olceklenmis sayisal ozellikler, B.adlar - adlari
%   Neden rastgele degil? Rastgele bolersek model gelecekten ornek gorur.
%   Ders notu: mean, std (Fonk s.23)

    n = length(O.Hedef);
    sinir1 = floor(0.70 * n);
    sinir2 = floor(0.85 * n);
    no = (1:n)';

    B.egitim    = no <= sinir1;                    % en eski %70
    B.dogrulama = no > sinir1 & no <= sinir2;      % sonraki %15
    B.test      = no > sinir2;                     % en yeni %15

    B.y = O.Hedef;
    B.saat = O.Saat;
    B.haftaSonu = O.HaftaSonu;
    B.adlar = {'Once1', 'Once24', 'Once168', 'Ort24', ...
               'Sicaklik', 'Nem', 'Ruzgar', 'GenelIsinim', 'YayilIsinim'};
    X = [O.Once1, O.Once24, O.Once168, O.Ort24, ...
         O.Sicaklik, O.Nem, O.Ruzgar, O.GenelIsinim, O.YayilIsinim];

    % Ortalama ve standart sapma YALNIZCA egitimden hesaplanir
    ort = mean(X(B.egitim, :));
    ss  = std(X(B.egitim, :));
    B.X = (X - ort) ./ ss;
end
