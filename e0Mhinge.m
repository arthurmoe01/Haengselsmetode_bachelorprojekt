function  [e0, M, c, w, s3, phase, es, e_top, ycr, N2, e3] = e0Mhinge(N,k,G,e0p)
% Returns e0 and M for given N and k

% determin e0 such that normal force equals N
e0=fzero(@callNMhinge,e0p,[],N,k,G);
% find M and c
[~, M, c, w, s3, phase, es, e_top, ycr, N2, e3]=NMhinge(e0,k,G);
end

function f = callNMhinge(e0,N,k,G)
% determine residual normal force, f
[Ni, ~, ~,~,~, ~, ~, ~, ~, ~, ~]=NMhinge(e0,k,G);
f = N-Ni;
end
