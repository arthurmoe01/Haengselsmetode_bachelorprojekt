function [N, M, c, w, s3, phase, es, e_top, ycr, N2, e3] = NMhinge(e0,k,G)
% NMhinge
% Hinge model for rectangular RC section.
% Calculates normal force N and moment M for given normal strain e0
% and curvature k. Also returns crack depth c and crack width w.

%% Material and geometry
fy    = G.fy;
h     = G.h;
s     = G.s;
t     = G.t;
ft    = G.ft;
fc    = G.fc;
Ec    = G.Ec;
a     = G.a;

Es    = G.Es;
ys    = G.ys;
As    = G.As;

alpha = G.alpha;
zeta  = G.zeta;
At    = G.At;
It    = (t*h^3)/12 + t*h*zeta^2 + (alpha-1)*As*(ys-zeta)^2;
phase = 0;

%% Initial values
ycr   = 0;
N2    = 0;
c     = 1e-10;

%% Strains
ect   = ft/Ec;                 % cracking strain
ecc   = -fc/Ec;                % concrete yielding strain in compression

e_top = e0 - 0.5*h*k;          % top strain
e3    = e0 + 0.5*h*k;         % bottom strain
es    = e0 + ys*k;             % steel strain

ycc   = (ecc - e0)/k;          % distance to start of concrete yielding

%% Crack width
w  = (Ec*e3 - ft)*s/(Ec + a*s);
s3 = Ec*e3;

%% Concrete yielding flag
if e_top > ecc
    flydning = 0;
else
    flydning = 1;
end

%% Phase 0: uncracked
if e3 <= ect
    phase = 0;
    N = At*Ec*e0;
    M = It*Ec*k;
end

%% Steel stress
if abs(es) >= 8e-2
    disp("steel broken")
elseif abs(es) >= fy/Es
    ss = fy;
else
    ss = Es*es;
end

%% Top compression warning
if e_top < -0.35e-2
    disp("The concrete is cracking at top")
end

%% Concrete stresses
s2 = ft;
s3 = Ec*((ft + a*s*e3)/(Ec + a*s));
s1 = Ec*(e0 - 0.5*h*k);


%% Phase 1 / Phase 2
yc = (ect - e0)/k;

if s3 > 0 && e3>ect
    %% Phase 1
    phase = 1;
    y3 = 0.5*h;

    if flydning == 0
        N1 = 0.5*(s1+s2)*(0.5*h + yc)*t;
        Nf = 0;
        e1 = (0.5*h + yc)*(s1 + 2*s2)/(3*(s1+s2)) - 0.5*h;
    else
        N1 = 0.5*(s1+s2)*(yc - ycc)*t;
        Nf = -fc*(0.5*h + ycc)*t;
        e1 = (1/3)*(ycc + yc)*(-fc + 2*s2)/(-fc+s2) - ycc;
    end

    N2 = 0.5*(s2+s3)*(y3-yc)*t;
    N3 = ss*As;

    e2 = y3 - (y3-yc)*(2*s2+s3)/(3*(s2+s3));
    ef = (-0.5*h + ycc)/2;

    N = N1 + N2 + N3 + Nf;
    M = N1*e1 + N2*e2 + N3*ys + Nf*ef;
    c = 0.5*h - yc;

elseif s3<=0 && e3>ect
    %% Phase 2
    phase = 2;
    ycr = (-ft/(a*s) - e0)/k;

    if flydning == 0
        N1 = 0.5*(s1+s2)*(0.5*h + yc)*t;
        Nf = 0;
        e1 = (1/3)*(0.5*h + yc)*(s1 + 2*s2)/(s1+s2) - 0.5*h;
    else
        N1 = 0.5*(s1+s2)*(yc - ycc)*t;
        Nf = -fc*(0.5*h + ycc)*t;
        e1 = ycc + (yc - ycc)*(-fc + 2*s2)/(3*(-fc + s2));
    end

    N2 = 0.5*s2*(ycr-yc)*t;
    N3 = ss*As;

    e2 = yc + (1/3)*(ycr-yc);
    ef = (-0.5*h + ycc)/2;

    N = N1 + N2 + N3 + Nf;
    M = N1*e1 + N2*e2 + N3*ys + Nf*ef;
    c = 0.5*h - yc;
end

end