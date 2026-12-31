%% BUTUN DOSYALARI SIRAYLA DENER
% Komut penceresine testEt yazin. Hatali adimda durur, dosyayi ve satiri yazar.
clear; clc; close all;
if ~exist('results', 'dir')
    mkdir('results');
end
adim = 'veriYukle';
try
    V = veriYukle(fullfile('data', 'raw'));
    kontrol(adim, length(V.Bolge1) == 52416 || length(V.Bolge1) == 52417);

    adim = 'onIsle';
    [H, ozet] = onIsle(V);
    kontrol(adim, ~any(isnan(H.Bolge1)) && ozet.saat > 8000);

    adim = 'ozellikCikar';
    O = ozellikCikar(H, 1);
    kontrol(adim, O.SaatNo(1) >= 168 && ~any(isnan(O.Ort24)));

    adim = 'veriBol';
    B = veriBol(O);
    kontrol(adim, sum(B.egitim) + sum(B.dogrulama) + sum(B.test) == length(O.Hedef) ...
                  && max(abs(mean(B.X(B.egitim, :)))) < 1e-6);

    adim = 'kontroller';
    kontroller(V, H, O, B);
    kontrol(adim, true);

    adim = 'kesifGrafik';
    kesifGrafik(H, max(O.SaatNo(B.egitim)), 'results');
    kontrol(adim, exist(fullfile('results', '2_sicaklik.png'), 'file') == 2);

    adim = 'performansHesapla';
    [a, b, c, d] = performansHesapla([100 120 140], [110 120 130]);
    kontrol(adim, abs(a - 6.667) < 0.01 && abs(b - 8.165) < 0.01 && ...
                  abs(c - 5.714) < 0.01 && abs(d - 0.75) < 0.01);

    adim = 'referansTahmin';
    [R1, R2] = referansTahmin(O, B.dogrulama);
    kontrol(adim, length(R1) == sum(B.dogrulama) && length(R2) == length(R1));

    adim = 'modelProfil';
    M1 = modelProfil(B, B.egitim, B.dogrulama);
    kontrol(adim, ~any(isnan(M1)));

    adim = 'modelRegresyon';
    [M2, b1] = modelRegresyon(B, B.egitim, B.dogrulama);
    X = [ones(length(B.y), 1), B.X, B.haftaSonu];
    X = X(B.egitim, :);
    b2 = inv(X' * X) * X' * B.y(B.egitim);     % formulun acik hali ayni sonucu vermeli
    kontrol(adim, max(abs(X * b1 - X * b2)) < 1);     % en fazla 1 kW fark

    adim = 'modelGenis';
    M3 = modelGenis(B, B.egitim, B.dogrulama);
    kontrol(adim, ~any(isnan(M3)));

    adim = 'karsilastir';
    S = karsilastir(O, B, B.dogrulama);
    kontrol(adim, all(S(:, 1) <= S(:, 2)));    % MAE hicbir zaman RMSE'yi gecemez

    adim = 'hataAnalizi';
    hataAnalizi(O, B, modelRegresyon(B, B.egitim, B.test), 1, 'M2 Regresyon', 'results');
    kontrol(adim, exist(fullfile('results', '4_hata_bolge1.png'), 'file') == 2);

    fprintf('\nHEPSİ TAMAM. Şimdi main, sonra enerjiGUI yazın.\n');
catch hata
    fprintf(2, '\n%s adımında hata: %s\n', adim, hata.message);
    if ~isempty(hata.stack)
        fprintf(2, 'Dosya: %s, satır: %d\n', hata.stack(1).name, hata.stack(1).line);
    end
end

function kontrol(ad, sonuc)
    if sonuc
        fprintf('[TAMAM] %s\n', ad);
    else
        error('Beklenen sonuç çıkmadı.');
    end
end
