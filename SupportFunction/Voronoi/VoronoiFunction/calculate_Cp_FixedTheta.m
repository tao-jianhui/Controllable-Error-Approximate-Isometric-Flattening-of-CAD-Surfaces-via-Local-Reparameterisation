function Cp = calculate_Cp_FixedTheta(ut,vt,nrb_surface,nurbs_d1,nurbs_d2,l,theta)
% 计算在(ut,vt)处的偏导数  ut,vt为数组
% 返回一个1*n的矩阵


n=length(ut);
[~,jac,hess] = nrbdeval1(nrb_surface,nurbs_d1,nurbs_d2, {ut, vt});

ru_nn=jac{1}; %ru
rv_nn=jac{2}; %rv

ruu_nn=hess{1,1}; %xuu
ruv_nn=hess{2,1}; %xuv
rvv_nn=hess{2,2}; %xvv

% 高效提取对角线（对角线元素索引）
idx = 1:n+1:n*n;
ru = reshape(ru_nn(:, idx), 3, n);
rv = reshape(rv_nn(:, idx), 3, n);
ruu = reshape(ruu_nn(:, idx), 3, n);
ruv = reshape(ruv_nn(:, idx), 3, n);
rvv = reshape(rvv_nn(:, idx), 3, n);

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

end

