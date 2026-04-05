function [cover_status, new_candidates] = analyzeCoverage(points, cellVertices, r_all)
% 分析Voronoi单元覆盖状态并生成候选点
% 输入：
%   points      - 点集 (n×2)
%   cellVertices - Voronoi单元顶点 (cell数组)
%   r_all       - 每个点对应的半径 (n×1)
% 输出：
%   cover_status - 每个单元是否全覆盖 (n×1逻辑数组)
%   new_candidates - 候选新点 (m×2)

n = size(points, 1);
maxNew = 500;
cover_status = false(n, 1);
candidates = [];

for i = 1:n
    verts = cellVertices{i};
    if isempty(verts) || size(verts, 1) < 3
        continue;
    end
    
    % 计算顶点到圆心的距离
    dists = sqrt(sum((verts - points(i, :)).^2, 2));
    uncovered = dists > r_all(i);
    
    cover_status(i) = ~any(uncovered);
    
    % 生成候选点
    if any(uncovered)
        uncovered_verts = verts(uncovered, :);
        uncovered_dists = dists(uncovered);
        
        [maxDist, idx] = max(uncovered_dists);
        farthest = uncovered_verts(idx, :);
        
        % 在圆心和最远顶点之间计算新点
        ratio = (maxDist + r_all(i)) / (2 * maxDist);
        new_pt = (1-ratio)*points(i, :) + ratio*farthest;
        
        candidates = [candidates; new_pt];
    end
end

% 去重并限制数量
if ~isempty(candidates)
    new_candidates = unique(candidates, 'rows', 'stable');
    if size(new_candidates, 1) > maxNew
        new_candidates = new_candidates(1:maxNew, :);
    end
else
    new_candidates = [];
end
end