
function Error=calculate_error_at_uv(ut,vt,u0,v0,nrb_surface,nurbs_d1,nurbs_d2,l)
dx = ut-u0;
dy = vt-v0;

theta = mod(atan2(dy, dx), 2*pi);


[~,jac,hess] = nrbdeval1(nrb_surface,nurbs_d1,nurbs_d2, {ut, vt});

ru=jac{1}; %ru
rv=jac{2}; %rv

ruu=hess{1,1}; %xuu
ruv=hess{2,1}; %xuv
rvv=hess{2,2}; %xvv


% 计算内积
dot_ruu_ru = sum(ruu .* ru, 1);
dot_ruu_rv = sum(ruu .* rv, 1);
dot_ruv_ru = sum(ruv .* ru, 1);
dot_ruv_rv = sum(ruv .* rv, 1);
dot_rvv_ru = sum(rvv .* ru, 1);
dot_rvv_rv = sum(rvv .* rv, 1);

%计算E,F,G对于uv 的偏导
Eu = 2 * dot_ruu_ru;
Ev = 2 * dot_ruv_ru;
Fu = dot_ruu_rv + dot_ruv_ru;
Fv = dot_ruv_rv + dot_rvv_ru;
Gu = 2 * dot_ruv_rv;
Gv = 2 * dot_rvv_rv;

% 计算中间项
term1 = (l(1).*Eu + l(2).*Ev).*cos(theta) + (l(3).*Eu + l(4).*Ev).*sin(theta);
term2 = (l(1).*Fu + l(2).*Fv).*cos(theta) + (l(3).*Fu + l(4).*Fv).*sin(theta);
term3 = (l(1).*Gu + l(2).*Gv).*cos(theta) + (l(3).*Gu + l(4).*Gv).*sin(theta);

% 计算 Cp
Cp = term1.^2 + 2 * term2.^2 + term3.^2;

Error=Cp*(dx^2+dy^2);