function f = yeniSekil(konum)
% YENISEKIL  Beyaz zeminli, ayri pencerede yeni bir grafik acar.
%   MATLAB koyu temadaysa grafikler de kararir; rapor icin acik temaya sabitler.

    f = figure('WindowStyle', 'normal', 'Color', 'w');
    set(f, 'Position', konum);
    try
        theme(f, 'light');
    catch
        % R2025a'dan eski surumlerde theme komutu yok, sorun degil
    end
end
