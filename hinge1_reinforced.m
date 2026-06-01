% HINGE MODEL
% Moment-curvature relation for hinge with prescribed normalforce

clear all
close all


% geometric properties
G.h=0.2;              % hinge height
G.s=0.1;            % hinge width
G.t=0.1;              % hinge thickness
G.Ac = G.h*G.t;       % area concrete 
G.As=200e-6;            
G.ys=0.45;            %distance from center to reinforcement

% material properties
G.fc = 30e6; 
G.ft= 3e6;           % tensile strength of concrete
G.Ec=30.0e9;          % elastic modulus of concrete
G.Es = 210.0e9;       % elastic modulus of steel
G.fy=550e6;           % yield strength of steel
Gf=200;               % fracture energy of concrete J/m^2
G.a=-G.ft^2/(2*Gf);   % slope of softening curve
G.alpha = G.Es/G.Ec;
G.zeta = G.ys*G.alpha*G.As/(G.Ac+G.alpha*G.As);
G.At = (G.alpha-1)*G.As+G.Ac;     %transformed area



% moment-curvature curve by stepping up curvature 
N=70e3;                  % prescribed normal force
i=0;
ect=G.ft/G.Ec;         % elastic strain limit for concrete
e0p=0.001*ect;         % initial guess for normal strain e0
kct=ect/(0.5*G.h);     % elastic curvature limit for concrete, krumning grænse
kapstart=1*kct;
kapend=40*kct;
nstep=40;
kapdelta=(kapend-kapstart)/nstep;
e0=zeros(1,nstep+1);
k=zeros(1,nstep+1);
M=zeros(1,nstep+1);
c = zeros(1,nstep+1);
w = zeros(1,nstep+1);
s3 = zeros(1,nstep+1);  %spændinger i bund af betonen
phase = zeros(1,nstep+1);
es = zeros(1,nstep+1);
e_top = zeros(1,nstep+1);
ycr = zeros(1,nstep+1);
N2 = zeros(1,nstep+1);
e3 = zeros(1,nstep+1);

for kap=kapstart:kapdelta:kapend
  i=i+1;
  k(i)=kap;
  [e0(i), M(i), c(i), w(i), s3(i), phase(i), es(i), e_top(i), ycr(i),N2(i), e3(i) ] = e0Mhinge(N,k(i),G,e0p);  % normal strain e0 and moment M
  e0p=e0(i);                              % update initial guess
end

% plot moment as a function of curvature
e0=[0 e0];
k=[0 k];
M=[0 M];
w=[0 w];
c = [0 c];
s3 = [0 s3];
ycr = [0 ycr];
N2 = [0 N2];
e_top = [0 e_top];
es = [0 es];

% phase = [ 0 phase]
% e_top
phase = [0 phase]
% es
% M
% w
% c
k
% e0
e3
ect = G.ft/G.Ec
ecc = -G.fc/G.Ec  ;            % flydning starter i beton
ycc = (ecc - e0)/k  ;      % afstand til punkt med flydning



%% Plot tværsnitstilstanden
plot_hinge_state_at_M(M, k, e0, c, w, G, 50)

plot_hinge_stress_at_M(M, k, e0, c, s3, phase, G, 50)
%plot(k,e0)
% c
% M
% kct = (ect-e0)*2/G.h
% e0

% Plot moment
figure
plot(k,M*10^-3)
xlabel('k [m^{-1}]')
ylabel('M [kNm]')
title('Moment')

figure
plot(k, M*10^-3, 'k', 'LineWidth', 1.1)   % sort linje

% Akser
ax = gca;
ax.FontSize = 9;
ax.LineWidth = 1;
ax.Box = 'off';

% Baggrund
set(gcf, 'Color', 'w')   % figur baggrund
set(gca, 'Color', 'w')   % plot baggrund

% Labels
xlabel('Krumning, k [m^{-1}]', 'FontSize', 10)
ylabel('Moment, M [kNm]', 'FontSize', 10)

% Grid (valgfrit men pænt)
grid off
ax.GridAlpha = 0.15;

% % Plot crack width 
% figure
% plot(k,w)
% xlabel('Curvature k')
% ylabel('w')
% title('Crack width')
% 
% Plot crack length
figure
plot(k,c)
xlabel('Curvature k')
ylabel('c')
title('crack length')
% 
% % Plot crack length
% figure
% plot(k,es)
% xlabel('Curvature k')
% ylabel('es')
% title('tøjning i stål')


e3 = e0 + k*(0.5*G.h);    % bottom fiber strain


s1 = G.Ec*(e0 - k*0.5*G.h);



% Beregning af trykzonen
y_tryk = G.h/2-e0/k;
%k(51);
%e0(51);
%y_tryk = G.h/2-e0(51)/k(51);
y_tryk;



G.fc/G.Ec
e_top
disp("nyt run")

% figure
% plot(k,e0)
% hold on
% plot(k,0.5*G.h*k)
% legend('e0','0.5hk')


% %lækker fiugr
% figure
% plot(k, M*10^-3, 'k', 'LineWidth', 1.2)
% hold on
% 
% % Punkt C
% kp = 0.00303;
% Mp = 3.2466;
% plot(kp, Mp, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5)
% text(kp, Mp, ' C', ...
%     'FontSize', 16, ...
%     'FontAngle', 'italic', ...
%     'VerticalAlignment', 'bottom', ...
%     'HorizontalAlignment', 'left')
% 
% 
% % Punkt A
% kp = 0;
% Mp = 0;
% plot(kp, Mp, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5)
% text(kp, Mp, ' A', ...
%     'FontSize', 16, ...
%     'FontAngle', 'italic', ...
%     'VerticalAlignment', 'bottom', ...
%     'HorizontalAlignment', 'left')
% % Punkt B
% kp = 0.001;
% Mp = 2;
% plot(kp, Mp, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5)
% text(kp, Mp, ' B', ...
%     'FontSize', 16, ...
%     'FontAngle', 'italic', ...
%     'VerticalAlignment', 'bottom', ...
%     'HorizontalAlignment', 'left')
% % Punkt D
% kp = 0.00442;
% Mp = 3.0067;
% plot(kp, Mp, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5)
% text(kp, Mp, ' D', ...
%     'FontSize', 16, ...
%     'FontAngle', 'italic', ...
%     'VerticalAlignment', 'bottom', ...
%     'HorizontalAlignment', 'left')

% 
% 
% % Akser og baggrund
% ax = gca;
% set(gcf, 'Color', 'w')
% set(gca, 'Color', 'w')
% set(gca, 'XTick', [], 'YTick', [])
% 
% ax.FontSize = 14;
% ax.LineWidth = 1.0;
% ax.Box = 'off';
% ax.TickDir = 'out';
% 
% % Labels
% xlabel('Krumning, k [m^{-1}]', 'FontSize', 16)
% ylabel('Moment, M [kNm]', 'FontSize', 16)
% 
% 
% % -------- PILE --------
% % Få akseposition i figur-koordinater
% ax_pos = ax.Position;
% 
% % X-akse pil (mod højre)
% annotation('arrow', ...
%     [ax_pos(1) ax_pos(1)+ax_pos(3)], ...
%     [ax_pos(2) ax_pos(2)], ...
%     'Color','k','LineWidth',1)
% 
% % Y-akse pil (opad)
% annotation('arrow', ...
%     [ax_pos(1) ax_pos(1)], ...
%     [ax_pos(2) ax_pos(2)+ax_pos(4)], ...
%     'Color','k','LineWidth',1)
% 
% % Ingen titel og ingen grid
% title('')
% grid off
% 
% 
% % Fjern top- og højreakse
% ax.XRuler.Box = 'off';
% ax.YRuler.Box = 'off';
% 
% % Gør akserne mere enkle
% xlim([0 max(k)*1.02])
% ylim([0 max(M)*1.08])
% 
