function V = veriYukle(klasor)
% VERIYUKLE  Tetouan CSV dosyasini okur ve sutunlari denetler.
%   Girdi : klasor - CSV'nin bulundugu klasor (data/raw)
%   Cikti : V - on dakikalik kayitlarin tablosu
%   Ders notu: readtable, detectImportOptions (Dosya s.37-38), fullfile (Dosya s.8)

    d = dir(fullfile(klasor, '*.csv'));
    if isempty(d)
        error('CSV bulunamadi. UCI''den indirdiginiz dosyayi %s klasorune koyun.', klasor);
    end
    dosya = fullfile(klasor, d(1).name);

    opts = detectImportOptions(dosya);
    if length(opts.VariableNames) ~= 9
        error('9 sutun bekleniyordu, %d bulundu. Dosyayi Excel''de acip kaydetmeden, indirdiginiz haliyle kullanin.', ...
              length(opts.VariableNames));
    end
    opts.VariableNames = {'Zaman', 'Sicaklik', 'Nem', 'Ruzgar', 'GenelIsinim', ...
                          'YayilIsinim', 'Bolge1', 'Bolge2', 'Bolge3'};
    opts.VariableTypes = [{'char'}, repmat({'double'}, 1, 8)];
    V = readtable(dosya, opts);

    % Tarih ay/gun/yil sirasinda (12/30/2017 = 30 Aralik). Turkce Windows bunu
    % gun/ay sanabilir, bu yuzden bicimi acikca yaziyoruz.
    V.Zaman = datetime(V.Zaman, 'InputFormat', 'M/d/yyyy H:mm');
    if any(isnat(V.Zaman))
        error('%d tarih okunamadi. CSV''nin ozgun hali kullanilmali.', sum(isnat(V.Zaman)));
    end
end
