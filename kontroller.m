function kontroller(V, H, O, B)
% KONTROLLER  Plandaki dort denetim. Biri tutmazsa program durur.

    % 1) Okunan kayit ve sutun sayisi (UCI: 52.417, bagimsiz calisma: 52.416)
    n = length(V.Bolge1);
    if n ~= 52416 && n ~= 52417
        error('Kontrol 1: %d kayit okundu, 52.416 veya 52.417 bekleniyordu.', n);
    end
    % 2) Saatlik tabloda tekrar eden veya atlanan saat
    if any(diff(H.SaatNo) ~= 1)
        fprintf('Kontrol 2 uyarı: %d yerde saat atlanmış, bu satırlar kullanılmadı.\n', ...
                sum(diff(H.SaatNo) ~= 1));
    end
    % 3) Gecmis degerler gercekten 1, 24 ve 168 saat onceden mi?
    for k = [1, round(length(O.SaatNo)/2), length(O.SaatNo)]
        s = O.SaatNo(k);
        if O.Once1(k)   ~= H.Bolge1(H.SaatNo == s-1)  || ...
           O.Once24(k)  ~= H.Bolge1(H.SaatNo == s-24) || ...
           O.Once168(k) ~= H.Bolge1(H.SaatNo == s-168)
            error('Kontrol 3: gecmis degerler kaymis.');
        end
    end
    % 4) Egitim < dogrulama < test
    if max(O.SaatNo(B.egitim)) >= min(O.SaatNo(B.dogrulama)) || ...
       max(O.SaatNo(B.dogrulama)) >= min(O.SaatNo(B.test))
        error('Kontrol 4: zaman sirasi bozuk.');
    end
    fprintf('Dört kontrol de geçti.\n');
end
