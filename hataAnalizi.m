function hataAnalizi(O, B, tahmin, bolge, modelAdi, klasor)
% HATAANALIZI  Secilen modelin test doneminde nerede yanildigini gosterir.
%   Girdi : O, B - ozellik tablosu ve veriBol ciktisi
%           tahmin - test satirlarinin tahmini, bolge - 1, 2, 3
%   Kirilimlar: saat, gun turu, tuketim duzeyi, en kotu 10 tahmin, Pareto
%   Ders notu: sort (Giris s.66), histogram ve bar (Cubuk s.3-7)

    t = B.test;
    gercek = B.y(t);
    hata = gercek - tahmin;
    yuzde = 100 * abs(hata) ./ abs(gercek);
    saat = O.Saat(t);
    haftaSonu = O.HaftaSonu(t) == 1;
    zaman = O.Zaman(t);

    % Saatlere gore
    saatHata = zeros(1, 24);
    for s = 0:23
        saatHata(s+1) = mean(abs(hata(saat == s)));
    end
    [enBuyuk, k] = max(saatHata);
    [enKucuk, m] = min(saatHata);
    fprintf('\nBölge %d hata analizi (%s)\n', bolge, modelAdi);
    fprintf('  En zor saat   : %02d:00, ortalama hata %.0f kW\n', k-1, enBuyuk);
    fprintf('  En kolay saat : %02d:00, ortalama hata %.0f kW\n', m-1, enKucuk);

    % Gun turune gore
    fprintf('  Hafta içi MAPE %%%.2f, hafta sonu MAPE %%%.2f\n', ...
            mean(yuzde(~haftaSonu)), mean(yuzde(haftaSonu)));

    % Tuketim duzeyine gore: sinirlar egitimden
    sirali = sort(B.y(B.egitim));
    alt = sirali(round(length(sirali) / 3));
    ust = sirali(round(2 * length(sirali) / 3));
    duzey = {'Düşük', 'Orta', 'Yüksek'};
    secim = {gercek <= alt, gercek > alt & gercek <= ust, gercek > ust};
    for d = 1:3
        fprintf('  %s tüketim: %4d saat, MAPE %%%.2f\n', ...
                duzey{d}, sum(secim{d}), mean(yuzde(secim{d})));
    end

    % En kotu 10 tahmin
    [~, sira] = sort(abs(hata), 'descend');
    fprintf('  En kötü 10 tahmin:\n');
    for i = 1:10
        r = sira(i);
        fprintf('    %s  gerçek %6.0f  tahmin %6.0f  hata %6.0f kW\n', ...
                datestr(zaman(r), 'dd.mm.yyyy HH:MM'), gercek(r), tahmin(r), hata(r));
    end

    yeniSekil([100 100 1200 700]);
    % Bir haftalik kesit
    subplot(2, 2, 1);
    h = 1:168;
    plot(h, gercek(h)/1000, 'k-', h, tahmin(h)/1000, 'b--', 'LineWidth', 1.5);
    grid on; xlim([1 168]); xlabel('Testin ilk haftası (saat)'); ylabel('bin kW');
    title(sprintf('Bölge %d: gerçek ve tahmin', bolge));
    legend('Gerçek', 'Tahmin', 'Location', 'southeast');
    % Hatalarin dagilimi
    subplot(2, 2, 2);
    histogram(hata, 40);
    grid on; xlabel('Hata = gerçek - tahmin (kW)'); ylabel('Saat sayısı');
    title('Hataların dağılımı');
    % Saate gore hata
    subplot(2, 2, 3);
    bar(0:23, saatHata);
    grid on; xlim([-1 24]); xlabel('Saat'); ylabel('Ortalama hata (kW)');
    title('Hangi saatte daha çok yanılıyor?');
    % Pareto
    subplot(2, 2, 4);
    [buyukten, sira] = sort(saatHata, 'descend');
    birikimli = 100 * cumsum(buyukten) / sum(buyukten);
    plot(1:24, birikimli, 'b-o', [1 24], [80 80], 'r--', 'LineWidth', 1.5);
    grid on; xlim([1 24]); ylim([0 100]);
    set(gca, 'XTick', 1:24, 'XTickLabel', sira - 1);
    xlabel('Saat (hatası büyükten küçüğe)'); ylabel('Toplam hatanın %''si');
    title(sprintf('Pareto: hatanın %%80''i %d saatten geliyor', find(birikimli >= 80, 1)));
    exportgraphics(gcf, fullfile(klasor, sprintf('4_hata_bolge%d.png', bolge)));
end
