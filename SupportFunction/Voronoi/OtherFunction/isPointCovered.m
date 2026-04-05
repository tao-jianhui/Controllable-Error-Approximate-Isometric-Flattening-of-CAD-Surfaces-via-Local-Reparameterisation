function is_covered = isPointCovered(point, centers, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0)
    % 检查点是否被任意圆形覆盖
    % 把常量打包成结构体，避免每次广播
const.nrb_surface = nrb_surface;
const.nurbs_d1    = nurbs_d1;
const.nurbs_d2    = nurbs_d2;
const.T0          = T0;
const.rho0        = rho0;

    is_covered = false;
    
    for k = 1:size(centers, 1)
        center = centers(k,:);
        dist = norm(point - center);
        
        % 计算该中心点的半径
        r_k = calculate_R(center(1), center(2), const);
        if dist <= r_k + 1e-6
            is_covered = true;
            return;
        end
    end
end