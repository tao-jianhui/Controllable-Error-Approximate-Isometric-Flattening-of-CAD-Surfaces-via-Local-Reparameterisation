function rOut = calculate_R(u0, v0, nrb_surface, nurbs_d1, nurbs_d2, T0, rhos)
max_k_iter=2;
[k, l] = calculate_coefficient_uvwr(u0, v0, nrb_surface, nurbs_d1);
rho0=rhos * min(svd([k(1),k(2);k(3),k(4)]));
% 在wr参数域上，theta角度离散取值
n_samples = 100;
theta = linspace(0, 2*pi, n_samples+1);
theta = theta(1:end-1);

% 初始化存储每个theta方向的r值
r_values = zeros(1, n_samples);

% 对每个theta离散值进行循环计算
for i = 1:n_samples
    rho = rho0;
    theta_i = theta(i);

    % 对每个theta方向执行3次迭代计算
    for k_iter = 1:max_k_iter
        [R, rhot] = cal_rmin_and_rho_t_FixedTheta(u0, v0, theta_i, nrb_surface, nurbs_d1, nurbs_d2, l, T0, rho);

        if R < rhot
            rho = (R + rhot) / 2;
        else
            r_values(i) = min(R, rho);
            break; % 跳出迭代循环
        end
    end

    % 如果3次迭代都更新了rho，再算一次
    if k_iter == max_k_iter % 执行了3次完整的迭代
        [R, ~] = cal_rmin_and_rho_t_FixedTheta(u0, v0, theta_i, nrb_surface, nurbs_d1, nurbs_d2,  l, T0, rho);
        r_values(i) = min(R, rho);
    end
end
r_uv = zeros(1, n_samples);
for i=1:n_samples

    theta_i=theta(i);
    %r_uv(i)=sqrt((l(1)*r_values(i)*cos(theta_i)+l(2)*r_values(i)*sin(theta_i))^2+(l(3)*r_values(i)*cos(theta_i)+l(4)*r_values(i)*sin(theta_i))^2);
    r_uv(i)=r_values(i)*sqrt((l(1)*cos(theta_i)+l(2)*sin(theta_i))^2+(l(3)*cos(theta_i)+l(4)*sin(theta_i))^2);
end
% 返回所有theta方向中的最小r值
rOut = min(min(r_uv),rhos);


end

