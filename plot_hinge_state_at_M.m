function plot_hinge_state_at_M(M, k, e0, c, w, G, Mtarget_kNm)
% plot_hinge_state_at_M
% Viser hængselsmodellens tværsnitstilstand ved et givent moment.
%
% Plot 1:
%   - tværsnit set fra siden (bredde b = G.t)
%   - revne som kile med længde c og åbning w
%   - armering vist som stang ind i planet
%   - neutralakse
%
% Plot 2:
%   - lineær tøjningsfordeling
%   - tydelige "trekanter" for tryk- og trækzone
%   - top-, bund- og ståltøjning markeret
%
% Input:
%   M           : momentvektor [Nm]
%   k           : krumningsvektor [1/m]
%   e0          : middeltøjning [-]
%   c           : revnelængde/revnedybde [m]
%   w           : revnevidde [m]
%   G           : geometri/materiale-struktur
%   Mtarget_kNm : ønsket moment [kNm]

    %% --- Find tilstand ved ønsket moment ---
    Mtarget = Mtarget_kNm * 1e3;   % Nm

    [Msort, idx] = sort(M);
    ksort  = k(idx);
    e0sort = e0(idx);
    csort  = c(idx);
    wsort  = w(idx);

    if Mtarget < min(Msort) || Mtarget > max(Msort)
        error('Mtarget ligger uden for det beregnede momentinterval.');
    end

    kM  = interp1(Msort, ksort,  Mtarget);
    e0M = interp1(Msort, e0sort, Mtarget);
    cM  = interp1(Msort, csort,  Mtarget);
    wM  = interp1(Msort, wsort,  Mtarget);

    %% --- Geometri ---
    h  = G.h;       % højde
    b  = G.t;       % vist bredde i sideview
    ys = G.ys;      % armeringens placering fra centrum, positiv nedad i din model
    phi = sqrt(4*G.As/pi);   % ækvivalent diameter [m]

    y_top = -h/2;
    y_bot =  h/2;

    % top-, bund- og ståltøjning
    e_top = e0M - kM*h/2;
    e_bot = e0M + kM*h/2;
    e_s   = e0M + kM*ys;

    % neutralakse
    if abs(kM) > 1e-16
        y_na = -e0M / kM;
    else
        y_na = NaN;
    end

    % revnespids (antager c målt fra bund op)
    y_crack_tip = y_bot - cM;

    % visuel opskalering af revnevidde, så den kan ses
    if wM > 0
        w_plot = min(max(wM*300, 0.0025), 0.025);   % [m], kun grafisk
    else
        w_plot = 0;
    end

    %% --- Figursetup ---
    figure('Color','w')
    tiledlayout(1,2,'TileSpacing','compact','Padding','compact')

    concrete_col = [0.93 0.91 0.86];
    steel_col    = [0.20 0.20 0.20];
    crack_col    = [0.75 0.10 0.10];
    na_col       = [0.20 0.45 0.90];
    comp_col     = [0.85 0.30 0.30];
    tens_col     = [0.25 0.45 0.85];

    %% =========================================================
    %% PLOT 1: TVÆRSNIT FRA SIDEN
    %% =========================================================
    nexttile
    hold on
    axis equal

    % Betonrektangel
    rectangle('Position',[-b/2, y_top, b, h], ...
              'FaceColor', concrete_col, ...
              'EdgeColor', 'k', ...
              'LineWidth', 1.2)

    % Revne som kile set fra siden
    if cM > 0
        patch([-w_plot/2, 0, w_plot/2], ...
              [y_bot,      y_crack_tip, y_bot], ...
              'w', ...
              'EdgeColor', crack_col, ...
              'LineWidth', 1.8)
    end

    % Tegn kontur igen ovenpå
    plot([-b/2 b/2 b/2 -b/2 -b/2], ...
         [y_top y_top y_bot y_bot y_top], ...
         'k', 'LineWidth', 1.2)

 



    % neutralakse
    if ~isnan(y_na) && y_na >= y_top && y_na <= y_bot
        plot([-b/2, b/2], [y_na, y_na], '--', ...
             'Color', na_col, 'LineWidth', 1.2)
        text(b/2 + 0.010, y_na, 'neutralakse', ...
             'FontSize',9, 'Color',na_col, 'VerticalAlignment','middle')
    end

    % dimensionslinje for revnelængde c
    if cM > 0
        xdim = -b/2 - 0.018;
        plot([xdim xdim], [y_crack_tip y_bot], 'k', 'LineWidth',0.9)
        plot([xdim-0.004 xdim+0.004], [y_bot y_bot], 'k', 'LineWidth',0.9)
        plot([xdim-0.004 xdim+0.004], [y_crack_tip y_crack_tip], 'k', 'LineWidth',0.9)

        text(xdim-0.003, (y_bot+y_crack_tip)/2, sprintf('c = %.1f mm', cM*1e3), ...
             'Rotation',90, 'FontSize',9, ...
             'HorizontalAlignment','center', 'VerticalAlignment','bottom')
    end

    % dimensionslinje for revnevidde w
    if wM > 0
        ydim = y_bot + 0.020;
      

        text(0, ydim + 0.004, sprintf('w = %.3f mm', wM*1e3), ...
             'FontSize',9, 'HorizontalAlignment','center', 'VerticalAlignment','bottom')
    end

    % lidt supplerende labels
    text(-b/2, y_top - 0.018, sprintf('M = %.2f kNm', Mtarget_kNm), 'FontSize',9)
    text(-b/2, y_top - 0.032, sprintf('k = %.3e 1/m', kM), 'FontSize',9)

    xlabel('Bredde, b [m]')
    ylabel('Højdekoordinat, y [m]')
    title('Tværsnitstilstand')
    set(gca,'YDir','reverse')
    box on

    xlim([-b/2 - 0.045, b/2 + 0.050])
    ylim([y_top - 0.040, y_bot + 0.045])

    %% =========================================================
    %% PLOT 2: TØJNINGSTILSTAND MED TREKANTER
    %% =========================================================
    nexttile
    hold on

    % lineær tøjningsfordeling
    y = linspace(y_top, y_bot, 400);
    eps_y = e0M + kM*y;

    % nulakse
    xline(0, ':', 'Color',[0.4 0.4 0.4], 'LineWidth',1.0)

    % udfyld/outline af tryk- og træktriangler
    if ~isnan(y_na) && y_na > y_top && y_na < y_bot
        % Trykzone: mellem top og neutralakse
        y_comp = [y_top, y_na, y_top];
        e_comp = [e_top, 0,    0];
        patch(e_comp, y_comp, comp_col, ...
              'FaceAlpha',0.10, 'EdgeColor',comp_col, 'LineWidth',1.5)

        % Trækzone: mellem neutralakse og bund
        y_tens = [y_na, y_bot, y_bot];
        e_tens = [0,    e_bot, 0];
        patch(e_tens, y_tens, tens_col, ...
              'FaceAlpha',0.10, 'EdgeColor',tens_col, 'LineWidth',1.5)
    end

    % den egentlige tøjningslinje ovenpå
    plot(eps_y, y, 'k', 'LineWidth',1.8)

    % markeringer
    plot(e_top, y_top, 'ko', 'MarkerFaceColor','k', 'MarkerSize',5)
    plot(e_bot, y_bot, 'ko', 'MarkerFaceColor','k', 'MarkerSize',5)
    plot(e_s, ys, 'o', 'MarkerFaceColor',[0.75 0.10 0.10], ...
         'MarkerEdgeColor','k', 'MarkerSize',6)

    if ~isnan(y_na) && y_na >= y_top && y_na <= y_bot
        plot(0, y_na, 'o', 'MarkerFaceColor',na_col, ...
             'MarkerEdgeColor','k', 'MarkerSize',5)
        yline(y_na, '--', 'Color',na_col, 'LineWidth',1.0)
    end

    % labels til punkter
    text(e_top, y_top, sprintf('  \\epsilon_{top} = %.2e', e_top), ...
         'FontSize',9, 'VerticalAlignment','bottom', 'Color',comp_col)

    text(e_bot, y_bot, sprintf('  \\epsilon_{bot} = %.2e', e_bot), ...
         'FontSize',9, 'VerticalAlignment','top', 'Color',tens_col)

    text(e_s, ys, sprintf('  \\epsilon_s = %.2e', e_s), ...
         'FontSize',9, 'VerticalAlignment','bottom', 'Color',[0.75 0.10 0.10])

    if ~isnan(y_na) && y_na >= y_top && y_na <= y_bot
        text(0, y_na, '  \epsilon = 0', ...
             'FontSize',9, 'VerticalAlignment','bottom', 'Color',na_col)
    end

    xlabel('Tøjning, \epsilon [-]')
    ylabel('Højdekoordinat, y [m]')
    title('Tøjningsfordeling')
    set(gca,'YDir','reverse')
    box on
    grid on

    legend({'\epsilon = 0', 'trykzone', 'trækzone', '\epsilon(y)', ...
            'top', 'bund', 'stål', 'neutralakse'}, ...
            'Location','best')
end