%% 辅助函数：过滤重复点
function actual_new = filterDuplicatePoints(existing_points, candidate_points)
% 从候选点中过滤掉已存在的点
    actual_new = [];
    tol = 1e-6; % 浮点精度容差
    
    for i = 1:size(candidate_points, 1)
        candidate = candidate_points(i, :);
        is_duplicate = false;
        
        % 检查是否与现有点重复
        for j = 1:size(existing_points, 1)
            if norm(candidate - existing_points(j, :)) < tol
                is_duplicate = true;
                break;
            end
        end
        
        if ~is_duplicate
            actual_new = [actual_new; candidate];
        end
    end
end