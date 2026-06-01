function plot_hinge_stress_at_M(M, k, e0, c, s3, phase, G, Mtarget_kNm)
% plot_hinge_stress_at_M
% Plotter spændingsfordelingen i hængselsmodellen ved et givent moment.
%
% INPUT:
%   M           : momentvektor [Nm]
%   k           : krumningsvektor [1/m]
%   e0          : middeltøjning [-]
%   c           : revnelængde [m]
%   s3          : betonspænding i bundfiber [Pa]
%   phase       : faseindikator
%   G           : geometri/materialer
%   Mtarget_kNm : ønsket moment [kNm]

    % --- målmoment ---
    Mtarget = Mtarget_kNm * 1e3;

    % --- sorter for interpolation ---
    [Msort, idx] = sort(M);
    ksort     = k(idx);
    e0sort    = e0(idx);
    csort     = c(idx);
    s3sort    = s3(idx);
    phasesort = phase(idx);

    if Mtarget < min(Msort) || Mtarget > max(Msort)
        error('Mtarget ligger uden for det beregnede momentinterval.');
    end

    % --- interpoler ---
    kM   = interp1(Msort, ksort,  Mtarget);
    e0M  = interp1(Msort, e0sort, Mtarget);
    cM   = interp1(Msort, csort,  Mtarget);
    s3M  = interp1(Msort, s3sort, Mtarget);

    [~, iNearest] = min(abs(Msort - Mtarget));
    phaseM = phasesort(iNearest);

    % --- geometri og materialer ---
    h  = G.h;
    ys = G.ys;
    Ec = G.Ec;
    Es = G.Es;
    ft = G.ft;
    fc = G.fc;
    fy = G.fy;

    y_top = -h/2;
    y_bot =  h/2;
    y = linspace(y_top, y_bot, 500);

    % --- lineær tøjningsfordeling ---
    eps_y = e0M + kM*y;

    % --- neutralakse ---
    if abs(kM) > 1e-16
        y_na = -e0M / kM;
    else
        y_na = NaN;
    end

    % --- revnespids ud fra c ---
    y_crack = y_bot - cM;

    % --- betonspænding ---
    sig_c = zeros(size(y));

    if phaseM == 0 || cM <= 0
        % Urevnet: helt lineær
        sig_c = Ec * eps_y;
    else
        for i = 1:length(y)
            if y(i) <= y_crack
                % over revnespids: lineær elastisk
                sig_c(i) = Ec * eps_y(i);
            else
                % under revnespids: lineær overgang fra ft til s3
                sig_c(i) = ft + (s3M - ft) * (y(i) - y_crack) / (y_bot - y_crack);
            end
        end
    end

    % trykbegrænsning
    sig_c(sig_c < -fc) = -fc;

    % stålspænding
    eps_s = e0M + kM*ys;
    sig_s = Es * eps_s;
    sig_s = max(min(sig_s, fy), -fy);

    % --- plot ---
    figure('Color','w')
    hold on

    xline(0, ':', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.0)

    % fyld tryk/træk
    sig_comp = sig_c;
    sig_comp(sig_comp > 0) = 0;

    sig_tens = sig_c;
    sig_tens(sig_tens < 0) = 0;

    patch([sig_comp*1e-6, zeros(size(sig_comp))], ...
          [y, fliplr(y)], ...
          [0.85 0.30 0.30], ...
          'FaceAlpha', 0.10, 'EdgeColor', 'none')

    patch([sig_tens*1e-6, zeros(size(sig_tens))], ...
          [y, fliplr(y)], ...
          [0.25 0.45 0.85], ...
          'FaceAlpha', 0.10, 'EdgeColor', 'none')

    % betonkurve
    plot(sig_c*1e-6, y, 'k', 'LineWidth', 1.8)

    % top og bund
    plot(sig_c(1)*1e-6, y_top, 'ko', 'MarkerFaceColor','k', 'MarkerSize',5)
    plot(sig_c(end)*1e-6, y_bot, 'ko', 'MarkerFaceColor','k', 'MarkerSize',5)

    % stål
    plot(sig_s*1e-6, ys, 'o', ...
         'MarkerSize', 7, ...
         'MarkerFaceColor', [0.75 0.10 0.10], ...
         'MarkerEdgeColor', 'k')

    % neutralakse
    if ~isnan(y_na) && y_na >= y_top && y_na <= y_bot
        yline(y_na, '--', 'Color', [0.20 0.45 0.90], 'LineWidth', 1.1)
        text(max(sig_c*1e-6)*0.65, y_na, ' neutralakse', ...
             'Color', [0.20 0.45 0.90], 'FontSize', 9, ...
             'VerticalAlignment', 'bottom')
    end

    % revnespids
    if phaseM ~= 0 && cM > 0 && y_crack >= y_top && y_crack <= y_bot
        yline(y_crack, '--', 'Color', [0.75 0.10 0.10], 'LineWidth', 1.1)
        text(max(sig_c*1e-6)*0.40, y_crack, ' revnespids', ...
             'Color', [0.75 0.10 0.10], 'FontSize', 9, ...
             'VerticalAlignment', 'bottom')
    end

    % labels
    text(sig_c(1)*1e-6, y_top, ...
         sprintf('  \\sigma_{top} = %.2f MPa', sig_c(1)*1e-6), ...
         'FontSize', 9, 'VerticalAlignment', 'bottom')

    text(sig_c(end)*1e-6, y_bot, ...
         sprintf('  \\sigma_{bot} = %.2f MPa', sig_c(end)*1e-6), ...
         'FontSize', 9, 'VerticalAlignment', 'top')

    text(sig_s*1e-6, ys, ...
         sprintf('  \\sigma_s = %.2f MPa', sig_s*1e-6), ...
         'FontSize', 9, 'VerticalAlignment', 'bottom', ...
         'Color', [0.75 0.10 0.10])

    xlabel('\sigma [MPa]')
    ylabel('Højdekoordinat, y [m]')
    title(sprintf('Spændingsfordeling ved M = %.2f kNm', Mtarget_kNm))
    set(gca, 'YDir', 'reverse')
    box on
    grid on
end