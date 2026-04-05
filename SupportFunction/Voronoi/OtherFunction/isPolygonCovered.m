function is_covered = isPolygonCovered(vertices, center, radius)
    % 检查多边形是否被圆形完全覆盖
    
    is_covered = true;
    
    % 检查所有顶点
    for j = 1:size(vertices, 1)
        dist = norm(vertices(j,:) - center);
        if dist > radius + 1e-9  % 加上小容差
            is_covered = false;
            return;
        end
    end
    
    
end
