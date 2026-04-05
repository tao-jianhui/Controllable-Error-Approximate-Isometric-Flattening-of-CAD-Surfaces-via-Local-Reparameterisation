function [final_points, final_PolyCells, mixed_points,mixed_r_all] = CalculateVoronoiMain(initial_points, rect, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0, max_iter)
% 基于Voronoi剖分的自适应圆形覆盖算法
% 输入：
%   initial_points - 初始点集 (n×2矩阵)
%   rect - 矩形区域 [xmin, xmax, ymin, ymax]
%   nrb_surface, nurbs_d1, nurbs_d2, T0, rho0 - 计算rmin所需参数
%   max_iter - 最大迭代次数
% 输出：
%   final_points   - 优化后的点集 (n×2)
%   final_PolyCells - 对应的Voronoi单元顶点 (cell数组)

% 初始化
points = initial_points;
converged = false;
iter = 0;

% 计算初始所有点的半径
r_all = computeAllR(points, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0);

% 主迭代循环
while ~converged && iter < max_iter
    iter = iter + 1;
    fprintf('迭代 %d: 点数 = %d\n', iter, size(points, 1));

    % 步骤1: 计算Voronoi单元
    cellVertices = voronoiClipRect(points, rect);

    % 步骤2: 分析覆盖状态
    [cover_status, new_candidates] = analyzeCoverage(points, cellVertices, r_all);

    % 步骤3: 处理未覆盖区域（添加新点）
    if ~isempty(new_candidates)
        fprintf('  发现 %d 个候选新点\n', size(new_candidates, 1));

        % 过滤重复点（与现有points比较）
        actual_new = filterDuplicatePoints(points, new_candidates);
        fprintf('  实际添加 %d 个新点\n', size(actual_new, 1));

        if ~isempty(actual_new)
            % 计算新点的半径
            new_r = computeAllR(actual_new, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0);

            % 更新点集和半径集
            points = [points; actual_new];
            r_all = [r_all; new_r];
        end
        continue; % 重新计算Voronoi
    end

    % 步骤4: 检查收敛性
    if all(cover_status)
        converged = true;
        fprintf('  收敛!\n');
    end
end

% 保存主迭代结果
final_points = points;
final_PolyCells = voronoiClipRect(final_points, rect);


optimized_points=zeros(size(final_points,1),2);
for i=1:size(final_points,1)
    optimized_points(i,:)=mean(final_PolyCells{i});
end

optimized_r_all=computeAllR(optimized_points, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0);


% 步骤4: 检查优化后的覆盖率
[optimized_cover_status, ~] = analyzeCoverage(optimized_points, final_PolyCells, optimized_r_all);
% 步骤4: 混合优化点和原始点
optimized_cover_status_2col = [optimized_cover_status, optimized_cover_status];  % 扩展为两列
mixed_points = optimized_points .* optimized_cover_status_2col + final_points .* (~optimized_cover_status_2col);

mixed_r_all=optimized_r_all.* optimized_cover_status+r_all.* (~optimized_cover_status);

end

