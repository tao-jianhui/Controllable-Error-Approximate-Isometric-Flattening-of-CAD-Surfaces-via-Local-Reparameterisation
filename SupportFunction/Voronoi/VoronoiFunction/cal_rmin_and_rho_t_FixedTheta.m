function [rmin, rho_t] = cal_rmin_and_rho_t_FixedTheta(u0, v0, theta, nrb_surface, nurbs_d1, nurbs_d2, l, T0, rho0)
% 在wr参数域上，固定theta方向上进行离散取值
n_samples = 50;
rho = linspace(0, rho0, n_samples+1);
rho = rho(2:end);  % 去掉第一个点(rho=0)

w=rho.*cos(theta);
r=rho.*sin(theta);

u=u0+l(1).*w+l(2).*r;
v=v0+l(3).*w+l(4).*r;
% 筛选有效点（参数在[0,1]范围内）
valid_mask = (u >= 0 & u <= 1 & v >= 0 & v <= 1);
valid_u = u(valid_mask);
valid_v = v(valid_mask);
valid_rho = rho(valid_mask);

% 检查是否有有效点
if isempty(valid_u)
    % 返回安全值
    rmin = rho0;  
    rho_t = rho0;  
else
    Cp = calculate_Cp_FixedTheta(valid_u,valid_v,nrb_surface,nurbs_d1,nurbs_d2,l,theta);


    % 找到Cp最大值及其位置
    [Cp_max, max_idx] = max(Cp);
    rho_t=valid_rho(max_idx);
    

    rmin= sqrt(T0 / Cp_max);
end

end
