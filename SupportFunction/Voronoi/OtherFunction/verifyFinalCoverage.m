

function verifyFinalCoverage(sampledense, points, rect, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0)
    % 验证最终覆盖

    %采样密度设置sampledense

    fprintf('\n最终验证:\n');
    fprintf('总点数: %d\n', size(points, 1));
    
    % 采样检查
    [X, Y] = meshgrid(linspace(rect(1), rect(2), sampledense), ...
                      linspace(rect(3), rect(4), sampledense));
    uncovered = 0;
    total = numel(X);
    
    for i = 1:numel(X)
        point = [X(i), Y(i)];
        if ~isPointCovered(point, points, nrb_surface, nurbs_d1, nurbs_d2, T0, rho0)
            uncovered = uncovered + 1;
        end
    end
    
    coverage_rate = (total - uncovered) / total * 100;
    fprintf('覆盖比例: %.2f%%\n', coverage_rate);
    
    if uncovered > 0
        fprintf('警告: 仍有未覆盖区域\n');
    end
end