function enerjiGUI()
% ENERJIGUI  Bolge, yontem ve hafta secip test sonuclarini gosteren arayuz.
%   Once main calistirilmis olmali; sonuclari results/sonuclar.mat'tan okur.

    dosya = fullfile('results', 'sonuclar.mat');
    if ~exist(dosya, 'file')
        error('Once main calistirin, arayuz onun sonuclarini gosterir.');
    end
    v = load(dosya);                              % v.sonuc ve v.adlar
    v.haftaSayisi = floor(length(v.sonuc(1).gercek) / 168);

    haftalar = cell(1, v.haftaSayisi);
    for h = 1:v.haftaSayisi
        ilk = v.sonuc(1).zaman((h-1)*168 + 1);
        haftalar{h} = sprintf('%d. hafta (%s)', h, datestr(ilk, 'dd.mm.yyyy'));
    end

    f = yeniSekil([100 100 1050 620]);
    set(f, 'Name', 'Tetouan Elektrik Tüketimi Tahmini', 'NumberTitle', 'off');

    etiket(f, 'Bölge', 0.90);
    k.bolge = acilir(f, {'Bölge 1', 'Bölge 2', 'Bölge 3'}, 1, 0.85, 'bolge');
    etiket(f, 'Yöntem', 0.78);
    k.yontem = acilir(f, v.adlar, v.sonuc(1).enIyi, 0.73, 'yontem');
    etiket(f, 'Test haftası', 0.66);
    k.hafta = acilir(f, haftalar, 1, 0.61, 'hafta');

    k.sonuc = uicontrol(f, 'Style', 'text', 'Tag', 'sonuc', 'Units', 'normalized', ...
        'Position', [0.03 0.24 0.22 0.33], 'FontSize', 11, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', 'w', 'ForegroundColor', 'k');
    k.kaydet = uicontrol(f, 'Style', 'pushbutton', 'String', 'Grafiği kaydet', 'Tag', 'kaydet', ...
        'Units', 'normalized', 'Position', [0.03 0.15 0.22 0.07], 'FontSize', 11);
    k.durum = uicontrol(f, 'Style', 'text', 'String', '', 'Tag', 'durum', 'Units', 'normalized', ...
        'Position', [0.03 0.04 0.22 0.09], 'FontSize', 10, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', 'w', 'ForegroundColor', 'k');
    k.ust = axes('Parent', f, 'Position', [0.34 0.48 0.62 0.44]);
    k.alt = axes('Parent', f, 'Position', [0.34 0.09 0.62 0.26]);

    set(k.bolge,  'Callback', @(kaynak, olay) guncelle(k, v));
    set(k.yontem, 'Callback', @(kaynak, olay) guncelle(k, v));
    set(k.hafta,  'Callback', @(kaynak, olay) guncelle(k, v));
    set(k.kaydet, 'Callback', @(kaynak, olay) kaydet(k, v));
    guncelle(k, v);
end

function guncelle(k, v)
    % Secime gore grafikleri ve yaziyi yeniler
    b = get(k.bolge, 'Value');
    y = get(k.yontem, 'Value');
    h = get(k.hafta, 'Value');
    [gercek, tahmin] = ciz(k.ust, k.alt, v, b, y, h);

    S = v.sonuc(b).S(y, :);
    [~, haftaRMSE, haftaMAPE] = performansHesapla(gercek, tahmin);
    yazi = {'Bütün test dönemi', ...
            sprintf('RMSE: %.0f kW', S(2)), ...
            sprintf('Yüzde hata: %%%.2f', S(3)), ...
            ' ', ...
            'Seçilen hafta', ...
            sprintf('RMSE: %.0f kW', haftaRMSE), ...
            sprintf('Yüzde hata: %%%.2f', haftaMAPE)};
    set(k.sonuc, 'String', yazi);
    set(k.durum, 'String', '');
end

function [gercek, tahmin] = ciz(ust, alt, v, b, y, h)
    % Ustte bir haftanin gercek ve tahmini, altta saatlik hatasi
    gunler = {'Paz', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt'};
    i = (h-1)*168 + (1:168);
    s = v.sonuc(b);
    gercek = s.gercek(i);
    tahmin = s.tahmin(i, y);
    isaret = find(s.saat(i) == 0)';               % her gunun 00:00'i
    ad = gunler(s.gun(i(isaret)) + 1);

    plot(ust, 1:168, gercek/1000, 'k-', 1:168, tahmin/1000, 'b--', 'LineWidth', 1.5);
    grid(ust, 'on');
    set(ust, 'XLim', [1 168], 'XTick', isaret, 'XTickLabel', ad);
    ylabel(ust, 'bin kW');
    title(ust, sprintf('Bölge %d, %s', b, v.adlar{y}));
    legend(ust, {'Gerçek', 'Tahmin'}, 'Location', 'southeast');

    bar(alt, 1:168, gercek - tahmin, 1);
    grid(alt, 'on');
    set(alt, 'XLim', [1 168], 'XTick', isaret, 'XTickLabel', ad);
    ylabel(alt, 'kW');
    title(alt, 'Hata = gerçek - tahmin');
end

function kaydet(k, v)
    % Ayni grafigi temiz bir pencerede cizip PNG olarak kaydeder
    b = get(k.bolge, 'Value');
    y = get(k.yontem, 'Value');
    h = get(k.hafta, 'Value');
    g = yeniSekil([150 150 900 600]);
    ust = axes('Parent', g, 'Position', [0.10 0.50 0.85 0.42]);
    alt = axes('Parent', g, 'Position', [0.10 0.09 0.85 0.28]);
    ciz(ust, alt, v, b, y, h);
    dosya = sprintf('gui_b%d_y%d_h%d.png', b, y, h);
    exportgraphics(g, fullfile('results', dosya));
    close(g);
    set(k.durum, 'String', {'results klasörüne kaydedildi:', dosya});
end

function etiket(f, yazi, y)
    uicontrol(f, 'Style', 'text', 'String', yazi, 'Units', 'normalized', ...
        'Position', [0.03 y 0.22 0.04], 'FontSize', 11, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'BackgroundColor', 'w', 'ForegroundColor', 'k');
end

function u = acilir(f, liste, deger, y, ad)
    u = uicontrol(f, 'Style', 'popupmenu', 'String', liste, 'Value', deger, 'Tag', ad, ...
        'Units', 'normalized', 'Position', [0.03 y 0.22 0.05], 'FontSize', 11);
end
