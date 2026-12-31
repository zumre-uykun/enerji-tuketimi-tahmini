%% TETOUAN SEHRINDE SAATLIK ELEKTRIK TUKETIMININ TAHMINI
% CEN319 MATLAB Programlama - 16. Grup
% Ece Irem Sas, Dilruba Tan, Zumre Uykun
%
% Amac: Uc bolgenin her biri icin bir sonraki saatin ortalama tuketimini
%       tahmin eden modelleri karsilastirmak.
% Calistirmak icin: CSV'yi data/raw klasorune koyun, komut penceresine main yazin.
clear; clc; close all;

klasor = 'results';
if ~exist(klasor, 'dir')
    mkdir(klasor);
end
adlar = {'R1 Önceki saat', 'R2 Dünkü saat', 'M1 Profil', 'M2 Regresyon', 'M3 Geniş regresyon'};

%% 1. Veriyi oku ve on isle
V = veriYukle(fullfile('data', 'raw'));
[H, ozet] = onIsle(V);
fprintf('ÖN İŞLEME\n');
fprintf('  Okunan kayıt               : %d\n', ozet.okunan);
fprintf('  Eksik değerli, silinen     : %d\n', ozet.eksik);
fprintf('  Tekrar eden, silinen       : %d\n', ozet.tekrar);
fprintf('  10 dakikadan farklı aralık : %d\n', ozet.bosluk);
fprintf('  Aykırı (3 sapma), silinmedi: %d, %d, %d (bölge 1, 2, 3)\n', ozet.aykiri);
fprintf('  Saatlik kayıt              : %d (eksik saat: %d)\n', ozet.saat, ozet.eksikSaat);

%% 2. Her bolge icin ozellik, bolme ve modeller
for bolge = 1:3
    O = ozellikCikar(H, bolge);
    B = veriBol(O);

    if bolge == 1
        kontroller(V, H, O, B);
        fprintf('Eğitim: %d, doğrulama: %d, test: %d saat\n', ...
                sum(B.egitim), sum(B.dogrulama), sum(B.test));
        kesifGrafik(H, max(O.SaatNo(B.egitim)), klasor);
    end

    % Model secimi dogrulama verisiyle yapilir
    [SD, ~] = karsilastir(O, B, B.dogrulama);
    [~, enIyi] = min(SD(3:5, 2));                 % RMSE'si en dusuk model
    enIyi = enIyi + 2;

    % Ozellik gruplarinin katkisi: grubu cikar, RMSE ne kadar artiyor?
    havasiz   = modelRegresyon(B, B.egitim, B.dogrulama, 1:4);
    gecmissiz = modelRegresyon(B, B.egitim, B.dogrulama, 5:9);
    [~, rHavasiz]   = performansHesapla(B.y(B.dogrulama), havasiz);
    [~, rGecmissiz] = performansHesapla(B.y(B.dogrulama), gecmissiz);

    % Test verisi yalnizca burada, bir kez kullanilir
    [ST, P] = karsilastir(O, B, B.test);

    fprintf('\n================ BÖLGE %d ================\n', bolge);
    yazdir('Doğrulama', adlar, SD);
    fprintf('Seçilen model: %s\n', adlar{enIyi});
    fprintf('M2''den hava çıkarılınca RMSE %.0f -> %.0f, geçmiş çıkarılınca -> %.0f\n', ...
            SD(4, 2), rHavasiz, rGecmissiz);
    yazdir('Test', adlar, ST);
    fark = 100 * (1 - ST(enIyi, 2) / min(ST(1:2, 2)));
    fprintf('Seçilen model, iyi referansa göre test RMSE''sini %%%.1f azalttı.\n', fark);
    hataAnalizi(O, B, P(:, enIyi), bolge, adlar{enIyi}, klasor);

    sonuc(bolge).zaman  = O.Zaman(B.test);        %#ok<SAGROW>
    sonuc(bolge).gun    = O.Gun(B.test);
    sonuc(bolge).saat   = O.Saat(B.test);
    sonuc(bolge).gercek = B.y(B.test);
    sonuc(bolge).tahmin = P;
    sonuc(bolge).S      = ST;
    sonuc(bolge).enIyi  = enIyi;
end

%% 3. Modelleri karsilastiran grafik
yeniSekil([120 120 1200 400]);
for bolge = 1:3
    subplot(1, 3, bolge);
    bar(sonuc(bolge).S(:, 2));
    grid on; set(gca, 'XTick', 1:5, 'XTickLabel', {'R1', 'R2', 'M1', 'M2', 'M3'});
    xlabel('Yöntem'); ylabel('Test RMSE (kW)');
    title(sprintf('Bölge %d: düşük olan iyi', bolge));
end
exportgraphics(gcf, fullfile(klasor, '3_model_karsilastirma.png'));

%% 4. Sonuclari kaydet
Bolge = kron((1:3)', ones(5, 1));
Yontem = repmat(adlar', 3, 1);
tum = [sonuc(1).S; sonuc(2).S; sonuc(3).S];
MAE = tum(:, 1); RMSE = tum(:, 2); MAPE = tum(:, 3); R2 = tum(:, 4);
writetable(table(Bolge, Yontem, MAE, RMSE, MAPE, R2), fullfile(klasor, 'test_sonuclari.csv'));
save(fullfile(klasor, 'sonuclar.mat'), 'sonuc', 'adlar');
fprintf('\nBitti. Tablo ve grafikler "%s" klasöründe. Arayüz için enerjiGUI yazın.\n', klasor);

%% Yardimci fonksiyon
function yazdir(baslik, adlar, S)
    fprintf('\n%s\n  %-20s %8s %8s %8s %8s\n', baslik, 'Yöntem', 'MAE', 'RMSE', 'MAPE', 'R2');
    for k = 1:length(adlar)
        fprintf('  %-20s %8.0f %8.0f %8.2f %8.3f\n', adlar{k}, S(k, :));
    end
end
