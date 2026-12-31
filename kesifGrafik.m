function kesifGrafik(H, sonSaat, klasor)
% KESIFGRAFIK  Veriyi tanitan grafikler. Yalnizca egitim donemi cizilir.
%   Girdi : H - saatlik tablo, sonSaat - egitimin son SaatNo degeri
%           klasor - grafiklerin kaydedilecegi yer
%   Ders notu: plot, subplot, scatter (Grafik s.9-18), exportgraphics (Dosya s.43)

    e = H.SaatNo <= sonSaat;
    saat = mod(H.SaatNo(e), 24);
    gun  = mod(floor(H.SaatNo(e) / 24), 7);
    haftaSonu = gun == 0 | gun == 6;
    Y = [H.Bolge1(e), H.Bolge2(e), H.Bolge3(e)] / 1000;
    sicaklik = H.Sicaklik(e);
    gunler = {'Paz', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt'};

    % 1) Saate ve gune gore ortalama tuketim
    yeniSekil([50 50 1200 650]);
    for b = 1:3
        ici = zeros(1, 24); sonu = zeros(1, 24); gunluk = zeros(1, 7);
        for s = 0:23
            ici(s+1)  = mean(Y(saat == s & ~haftaSonu, b));
            sonu(s+1) = mean(Y(saat == s &  haftaSonu, b));
        end
        for g = 0:6
            gunluk(g+1) = mean(Y(gun == g, b));
        end
        subplot(2, 3, b);
        plot(0:23, ici, 'b-', 0:23, sonu, 'r--', 'LineWidth', 2);
        grid on; xlim([0 23]); xlabel('Saat'); ylabel('Tüketim (bin kW)');
        title(sprintf('Bölge %d: günün saatleri', b));
        legend('Hafta içi', 'Hafta sonu', 'Location', 'northwest');

        subplot(2, 3, b + 3);
        bar(0:6, gunluk);
        grid on; set(gca, 'XTick', 0:6, 'XTickLabel', gunler);
        xlabel('Gün'); ylabel('Tüketim (bin kW)');
        title(sprintf('Bölge %d: haftanın günleri', b));
    end
    exportgraphics(gcf, fullfile(klasor, '1_saat_ve_gun.png'));

    % 2) Sicaklik ve tuketim
    yeniSekil([80 80 1200 400]);
    for b = 1:3
        subplot(1, 3, b);
        scatter(sicaklik, Y(:, b), 6, 'b');
        grid on; xlabel('Sıcaklık (°C)'); ylabel('Tüketim (bin kW)');
        title(sprintf('Bölge %d', b));
    end
    exportgraphics(gcf, fullfile(klasor, '2_sicaklik.png'));
end
