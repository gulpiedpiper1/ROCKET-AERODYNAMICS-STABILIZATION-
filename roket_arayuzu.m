function roket_arayuzu_pro_v7_with_values
    % --- ANA PENCERE AYARLARI ---
    anaPencere = figure('Name','Roket Analiz Pro V7',...
        'NumberTitle','off',...
        'Position',[100 100 1280 720],... 
        'Color',[0.95 0.95 0.95],... 
        'MenuBar','none',...
        'Resize','on');
    movegui(anaPencere, 'center');

    % Başlık
    uicontrol('Style','text','Position',[0 660 1280 50],...
        'String','ROKET AERODİNAMİK SİMÜLATÖRÜ','FontSize',22,...
        'FontWeight','bold','ForegroundColor',[0.2 0.2 0.2],...
        'BackgroundColor',[0.95 0.95 0.95]);

    % --- SOL PANEL (Girdiler) ---
    sol_panel = uipanel(anaPencere,'Title','GİRDİ PARAMETRELERİ','Position',[0.02 0.05 0.20 0.85],...
        'BackgroundColor',[0.9 0.9 0.9],'ForegroundColor','k','FontWeight','bold','FontSize',10);

    function h = createIn(y, txt, val)
        uicontrol(sol_panel,'Style','text','Position',[10 y 140 20],'String',txt,...
            'BackgroundColor',[0.9 0.9 0.9],'ForegroundColor','k',...
            'HorizontalAlignment','left','FontSize',9,'FontWeight','bold');
        h = uicontrol(sol_panel,'Style','edit','Position',[150 y 60 24],'String',val,...
            'BackgroundColor',[1 1 1],'ForegroundColor','k',...
            'FontWeight','bold','FontSize',10);
    end

    % Varsayılan değerler
    edit_D   = createIn(520, 'Gövde Çapı (m)', '0.025');
    edit_L   = createIn(480, 'Roket Boyu (m)', '0.47');
    edit_S   = createIn(440, 'Referans Alan (m²)', '0.00049');
    edit_m   = createIn(400, 'Kütle (kg)', '0.115');
    edit_V   = createIn(360, 'Hız (m/s)', '80');
    edit_AoA = createIn(320, 'Hücum Açısı (°)', '5.0');
    edit_T   = createIn(280, 'İtki (N)', '12');
    edit_h   = createIn(240, 'İrtifa (m)', '100');
    edit_CP  = createIn(200, 'CP (m)', '0.38');
    edit_CG  = createIn(160, 'CG (m)', '0.29');

    % --- ORTA PANEL (Butonlar ve Sonuçlar) ---
    orta_panel = uipanel(anaPencere,'Position',[0.23 0.05 0.25 0.85],...
        'BackgroundColor',[0.95 0.95 0.95],'BorderType','none');

    % Hesapla Butonu
    uicontrol(orta_panel,'Style','pushbutton','String','HESAPLA',...
        'Position',[10 560 280 50],...
        'FontSize',14,'FontWeight','bold',...
        'BackgroundColor',[0.2 0.6 1],'ForegroundColor','w',...
        'Callback',@hesapla_callback);

    % Formülleri Göster Butonu
    uicontrol(orta_panel,'Style','pushbutton','String','FORMÜLLERİ GÖSTER',...
        'Position',[10 505 135 40],...
        'FontSize',9,'FontWeight','bold',...
        'BackgroundColor',[0.4 0.4 0.4],'ForegroundColor','w',...
        'Callback',@formul_goster_callback);

    % Kaydet Butonu
    uicontrol(orta_panel,'Style','pushbutton','String','SONUÇLARI KAYDET',...
        'Position',[155 505 135 40],...
        'FontSize',9,'FontWeight','bold',...
        'BackgroundColor',[0.3 0.7 0.4],'ForegroundColor','w',...
        'Callback',@kaydet_callback);

    uicontrol(orta_panel,'Style','text','String','ANALİZ SONUÇLARI',...
        'Position',[10 460 280 30],'BackgroundColor',[0.95 0.95 0.95],...
        'ForegroundColor','k','FontSize',11,'FontWeight','bold');

    % Sonuç Kutusu
    sonuc_kutusu = uicontrol(orta_panel,'Style','listbox','Position',[10 20 280 430],...
        'BackgroundColor',[1 1 1],...
        'ForegroundColor',[0 0 0],...
        'FontName','Consolas','FontSize',10);

    % --- SAĞ PANEL (Grafikler) ---
    sag_panel = uipanel(anaPencere,'Position',[0.50 0.05 0.48 0.85],...
        'BackgroundColor',[0.95 0.95 0.95],'BorderType','none');
    
    tab_group = uitabgroup(sag_panel,'Position',[0 0 1 1]);
    
    tab_stabilite = uitab(tab_group,'Title','GEOMETRİ VE DENGE');
    ax_stabilite = axes('Parent',tab_stabilite,'Color',[1 1 1],...
        'Position',[0.05 0.15 0.9 0.8]);
    
    tab_grafik = uitab(tab_group,'Title','GRAFİKLER');
    ax_grafik = axes('Parent',tab_grafik,'Position',[0.15 0.20 0.80 0.70],...
        'Color','w');
    
    bg = uibuttongroup(tab_grafik,'Position',[0.1 0.01 0.8 0.08],...
        'BackgroundColor',[0.95 0.95 0.95],'BorderType','none');
    uicontrol(bg,'Style','radiobutton','String','Normal Kuvvet','Position',[10 5 100 20],'BackgroundColor',[0.95 0.95 0.95],'Callback',@(s,e)cizdir('CN'));
    uicontrol(bg,'Style','radiobutton','String','Sürükleme','Position',[120 5 100 20],'BackgroundColor',[0.95 0.95 0.95],'Callback',@(s,e)cizdir('CD'));
    uicontrol(bg,'Style','radiobutton','String','Stabilite','Position',[230 5 100 20],'BackgroundColor',[0.95 0.95 0.95],'Callback',@(s,e)cizdir('SM'));

    % Veri Saklama
    data = struct();

    % --- HESAPLAMA FONKSİYONU ---
    function hesapla_callback(~,~)
        try
            % Girdileri Al
            D = str2double(get(edit_D,'String'));
            L_roket = str2double(get(edit_L,'String'));
            S = str2double(get(edit_S,'String'));
            V = str2double(get(edit_V,'String'));
            AoA_deg = str2double(get(edit_AoA,'String'));
            AoA_rad = deg2rad(AoA_deg);
            h = str2double(get(edit_h,'String'));
            CP = str2double(get(edit_CP,'String'));
            CG = str2double(get(edit_CG,'String'));

            % Atmosfer
            [~, a, ~, rho] = standartAtmosfer(h);
            Mach = V / a;
            q = 0.5 * rho * V^2; 

            % --- HESAPLAMALAR ---
            CN_b_coeff = 1.88 * AoA_rad; 
            CN_k_coeff = pi * AoA_rad; 
            
            Nb = q * S * CN_b_coeff; 
            Nk = q * S * CN_k_coeff; 
            N_total = Nb + Nk;       

            Lift = N_total * cos(AoA_rad); 
            
            Cd_base = 0.2; 
            Cd_wave = 0; if Mach > 0.8, Cd_wave = 0.3/sqrt(abs(Mach^2-1)+0.1); end
            CD = 0.3 + Cd_wave + 0.05*(CN_b_coeff+CN_k_coeff)^2;
            Drag = q * S * CD;
            
            Moment = N_total * (CP - CG);
            SM = (CP - CG) / D;

            % --- VERİLERİ KAYDET (Formül penceresi için) ---
            data.val_q = q;
            data.val_Nb = Nb;
            data.val_Nk = Nk;
            data.val_Lift = Lift;
            data.val_Drag = Drag;
            data.val_Moment = Moment;
            data.val_SM = SM;
            data.val_CP = CP;
            data.val_CG = CG;
            data.val_D = D;

            % --- SONUÇ KUTUSU ---
            strs = {};
            strs{end+1} = '--------------------------------';
            strs{end+1} = '      UÇUŞ KOŞULLARI';
            strs{end+1} = '--------------------------------';
            strs{end+1} = sprintf('%-18s : %8.2f', 'Hiz (Mach)', Mach);
            strs{end+1} = sprintf('%-18s : %8.0f Pa', 'Dinamik Basinc', q);
            strs{end+1} = ' ';
            strs{end+1} = '--------------------------------';
            strs{end+1} = '    AERODİNAMİK YÜKLER';
            strs{end+1} = '--------------------------------';
            strs{end+1} = sprintf('%-18s : %8.2f N', 'Govde Yuku (Nb)', Nb);
            strs{end+1} = sprintf('%-18s : %8.2f N', 'Kanat Yuku (Nk)', Nk);
            strs{end+1} = sprintf('%-18s : %8.2f N', 'TOPLAM YUK', N_total);
            strs{end+1} = ' ';
            strs{end+1} = '--------------------------------';
            strs{end+1} = '       KUVVETLER';
            strs{end+1} = '--------------------------------';
            strs{end+1} = sprintf('%-18s : %8.2f N', 'Kaldirma (Lift)', Lift);
            strs{end+1} = sprintf('%-18s : %8.2f N', 'Surukleme (Drag)', Drag);
            strs{end+1} = sprintf('%-18s : %8.2f Nm', 'Moment', Moment);
            strs{end+1} = ' ';
            strs{end+1} = '--------------------------------';
            strs{end+1} = '   STABİLİTE VE DENGE';
            strs{end+1} = '--------------------------------';
            strs{end+1} = sprintf('%-18s : %8.2f m', 'CP Konumu', CP);
            strs{end+1} = sprintf('%-18s : %8.2f m', 'CG Konumu', CG);
            strs{end+1} = sprintf('%-18s : %8.2f cal', 'STATIK MARJ', SM);
            strs{end+1} = '--------------------------------';
            
            if SM < 0, dur = 'KARARSIZ (TEHLIKE)';
            elseif SM < 1, dur = 'DUSUK STABILITE';
            elseif SM > 3, dur = 'ASIRI STABIL';
            else, dur = 'STABIL (UYGUN)'; end
            strs{end+1} = sprintf('DURUM: %s', dur);
            
            set(sonuc_kutusu,'String',strs);

            data.results = strs;
            data.mach = 0.1:0.05:3.0;
            data.aoa = -5:20;
            data.CN_plot = (1.88 + pi) * deg2rad(data.aoa); 
            data.CD_plot = 0.3 + (0.3./sqrt(data.mach.^2+0.1));
            data.SM_plot = (CP - (CG - 0.05*data.mach)) ./ D;

            cizdir('CN');
            roketCiz(ax_stabilite, L_roket, D, CG, CP);
        catch me
            errordlg(['Hesaplama Hatası: ' me.message]);
        end
    end

    % --- KAYDETME FONKSİYONU ---
    function kaydet_callback(~,~)
        if ~isfield(data, 'results')
            msgbox('Önce HESAPLA butonuna basınız.','Uyarı','warn');
            return;
        end
        [file, path] = uiputfile('Roket_Analiz_Raporu.txt', 'Kaydet');
        if isequal(file,0), return; end
        
        fullPath = fullfile(path, file);
        fid = fopen(fullPath, 'w');
        fprintf(fid, 'ROKET ANALIZ RAPORU\n');
        fprintf(fid, 'Tarih: %s\n', datestr(now));
        for i = 1:length(data.results)
            fprintf(fid, '%s\n', data.results{i});
        end
        fclose(fid);
        msgbox(['Dosya kaydedildi: ' file], 'Tamam');
    end

    % --- FORMÜL GÖSTERME (DEĞERLERİ DE YAZAN VERSİYON) ---
    function formul_goster_callback(~,~)
        f = figure('Name','Hesaplama Formülleri ve Değerler','NumberTitle','off',...
            'Position',[300 100 600 750],'Color','w','MenuBar','none');
        
        axis off;
        y_pos = 0.95; step = 0.11;
        
        % Hesaplama yapılmış mı kontrol et
        hesaplandi = isfield(data, 'val_q');
        
        % Başlık
        text(0.5, 0.98, 'KULLANILAN FORMÜLLER VE SONUÇLAR', 'HorizontalAlignment','center','FontSize',12,'FontWeight','bold');

        % 1. Dinamik Basınç
        text(0.05, y_pos, '\bf 1. Dinamik Basınç (q):', 'Interpreter','tex','FontSize',10,'Color','k');
        form_str = '$$q = \frac{1}{2} \rho V^2$$';
        if hesaplandi, form_str = sprintf('$$q = \\frac{1}{2} \\rho V^2 \\approx \\mathbf{%.0f\\, Pa}$$', data.val_q); end
        text(0.10, y_pos-0.03, form_str, 'Interpreter','latex','FontSize',13);
        y_pos = y_pos - step;

        % 2. Gövde Yükü (Nb)
        text(0.05, y_pos, '\bf 2. Gövde Normal Kuvveti (N_b):', 'Interpreter','tex','FontSize',10,'Color','k');
        form_str = '$$N_b = q S C_{N_b}$$';
        if hesaplandi, form_str = sprintf('$$N_b = q S (1.88\\alpha) \\approx \\mathbf{%.2f\\, N}$$', data.val_Nb); end
        text(0.10, y_pos-0.03, form_str, 'Interpreter','latex','FontSize',13);
        y_pos = y_pos - step;

        % 3. Kanat Yükü (Nk)
        text(0.05, y_pos, '\bf 3. Kanat Normal Kuvveti (N_k):', 'Interpreter','tex','FontSize',10,'Color','k');
        form_str = '$$N_k = q S C_{N_k}$$';
        if hesaplandi, form_str = sprintf('$$N_k = q S (\\pi\\alpha) \\approx \\mathbf{%.2f\\, N}$$', data.val_Nk); end
        text(0.10, y_pos-0.03, form_str, 'Interpreter','latex','FontSize',13);
        y_pos = y_pos - step;

        % 4. Toplam Yük
        text(0.05, y_pos, '\bf 4. Toplam Normal Kuvvet (N):', 'Interpreter','tex','FontSize',10,'Color','k');
        form_str = '$$N_{total} = N_b + N_k$$';
        if hesaplandi, form_str = sprintf('$$N_{total} = N_b + N_k \\approx \\mathbf{%.2f\\, N}$$', data.val_Nb + data.val_Nk); end
        text(0.10, y_pos-0.03, form_str, 'Interpreter','latex','FontSize',13);
        y_pos = y_pos - step;

        % 5. Lift
        text(0.05, y_pos, '\bf 5. Kaldırma Kuvveti (Lift):', 'Interpreter','tex','FontSize',10,'Color','k');
        form_str = '$$L \approx N \cos(\alpha)$$';
        if hesaplandi, form_str = sprintf('$$L \\approx N \\cos(\\alpha) \\approx \\mathbf{%.2f\\, N}$$', data.val_Lift); end
        text(0.10, y_pos-0.03, form_str, 'Interpreter','latex','FontSize',13);
        y_pos = y_pos - step;

        % 6. Moment
        text(0.05, y_pos, '\bf 6. Aerodinamik Moment (M):', 'Interpreter','tex','FontSize',10,'Color','k');
        form_str = '$$M = N (CP - CG)$$';
        if hesaplandi, form_str = sprintf('$$M = N (%.2f - %.2f) \\approx \\mathbf{%.2f\\, Nm}$$', data.val_CP, data.val_CG, data.val_Moment); end
        text(0.10, y_pos-0.03, form_str, 'Interpreter','latex','FontSize',13);
        y_pos = y_pos - step;

        % 7. Statik Marj (SM) - CP ve CG Burada da yazıyor
        text(0.05, y_pos, '\bf 7. Statik Marj (SM):', 'Interpreter','tex','FontSize',10,'Color','k');
        form_str = '$$SM = \frac{CP - CG}{D}$$';
        if hesaplandi
            form_str = sprintf('$$SM = \\frac{%.2f - %.2f}{%.3f} \\approx \\mathbf{%.2f\\, cal}$$', ...
                data.val_CP, data.val_CG, data.val_D, data.val_SM);
        end
        text(0.10, y_pos-0.03, form_str, 'Interpreter','latex','FontSize',13);
        
        % CP ve CG Bilgisi
        y_pos = y_pos - step;
        if hesaplandi
            info_str = sprintf('\\bf Kullanılan Değerler: CP = %.2f m, CG = %.2f m', data.val_CP, data.val_CG);
            text(0.05, y_pos, info_str, 'Interpreter','tex','FontSize',10,'Color',[0.6 0.1 0.1]);
        end
    end

    % --- ÇİZİM FONKSİYONLARI ---
    function roketCiz(ax, L, D, CG, CP)
        cla(ax); hold(ax,'on'); 
        govdeRenk = [1 0.8 0.8]; kanatRenk = [0.8 0.5 0.7]; cizgiRenk = [0.2 0.2 0.2];
        
        fill(ax, [0 L L 0], [-D/2 -D/2 D/2 D/2], govdeRenk, 'EdgeColor', cizgiRenk, 'LineWidth', 2);
        
        burunL = D*3.0; 
        xx = linspace(-burunL, 0, 30); 
        yy = (D/2) * (1 - (xx./-burunL).^2).^0.5;
        patch(ax, [xx fliplr(xx)], [yy -fliplr(yy)], kanatRenk, 'EdgeColor', cizgiRenk, 'LineWidth', 2);
        
        kanatL = D*2.0; kanatH = D*2.0;
        kX = [L-kanatL, L, L-kanatL*0.2, L-kanatL*0.8];
        patch(ax, kX, [D/2 D/2 D/2+kanatH D/2+kanatH], kanatRenk, 'EdgeColor', cizgiRenk, 'LineWidth', 2);
        patch(ax, kX, [-D/2 -D/2 -D/2-kanatH -D/2-kanatH], kanatRenk, 'EdgeColor', cizgiRenk, 'LineWidth', 2);
        
        plot(ax, CG, 0, 'p', 'MarkerSize', 18, 'MarkerFaceColor', 'y', 'Color', 'k');
        text(ax, CG, D*1.5, 'CG', 'Color', [0.8 0.6 0], 'FontWeight', 'bold', 'HorizontalAlignment', 'center','FontSize',12);
        plot(ax, [CG CG], [0 -D*2], '--k');
        text(ax, CG, -D*2.5, sprintf('%.2f m', CG), 'Color', 'k', 'FontWeight', 'bold', 'HorizontalAlignment', 'center','FontSize',10);
        
        plot(ax, CP, 0, 'h', 'MarkerSize', 16, 'MarkerFaceColor', 'r', 'Color', 'k');
        text(ax, CP, D*1.5, 'CP', 'Color', 'r', 'FontWeight', 'bold', 'HorizontalAlignment', 'center','FontSize',12);
        plot(ax, [CP CP], [0 -D*3.5], '--r');
        text(ax, CP, -D*4.0, sprintf('%.2f m', CP), 'Color', 'r', 'FontWeight', 'bold', 'HorizontalAlignment', 'center','FontSize',10);
        
        axis(ax, 'equal'); xlim(ax, [-burunL*1.2, L*1.1]);
        title(ax, 'ROKET GEOMETRİSİ', 'Color', 'k', 'FontSize', 12);
        set(ax, 'Color', 'w', 'YTick', []);
    end

    function cizdir(tip)
        if ~isfield(data,'aoa'), return; end
        cla(ax_grafik); hold(ax_grafik,'on'); grid(ax_grafik,'on');
        switch tip
            case 'CN', plot(ax_grafik, data.aoa, data.CN_plot, 'b-', 'LineWidth', 2); xlabel('Hücum Açısı (Derece)'); ylabel('Kuvvet Katsayısı'); title('Normal Kuvvet Değişimi');
            case 'CD', plot(ax_grafik, data.mach, data.CD_plot, 'r-', 'LineWidth', 2); xlabel('Hız (Mach)'); ylabel('Sürükleme Katsayısı'); title('Sürükleme Değişimi');
            case 'SM', plot(ax_grafik, data.mach, data.SM_plot, 'm-', 'LineWidth', 2); xlabel('Hız (Mach)'); ylabel('Statik Marj (cal)'); yline(ax_grafik, 1, 'k--'); title('Stabilite Değişimi');
        end
        set(ax_grafik, 'FontSize', 10);
    end

    function [T, a, P, rho] = standartAtmosfer(h)
        if h>11000, h=11000; end
        T = 288.15 - 0.0065*h; P = 101325 * (T/288.15)^5.2561; rho = P / (287.05 * T); a = sqrt(1.4 * 287.05 * T);
    end
end