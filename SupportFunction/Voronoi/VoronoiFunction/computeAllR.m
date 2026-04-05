%% 辅助函数：计算所有点的半径
function r_all = computeAllR(points, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0)
% 批量计算点的半径
    n = size(points, 1);
    r_all = zeros(n, 1);
    parfor i = 1:n
        u0 = points(i, 1);
        v0 = points(i, 2);
        r_all(i) = calculate_R(u0, v0, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0);
    end
end

