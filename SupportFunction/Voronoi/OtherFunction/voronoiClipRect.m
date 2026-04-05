function cellVertices = voronoiClipRect(points, rect)
    % 最简洁的实现：外部点法计算矩形内Voronoi单元顶点
    % 输入：points - n×2矩阵，rect - [xmin, xmax, ymin, ymax]
    % 输出：每个点对应的多边形顶点数组
    
    
    % 生成外部点
    extPoints = createExternalPoints(rect);
    allPoints = [points; extPoints];
    
    % 计算Voronoi
    [V, C] = voronoin(allPoints);
    
    % 初始化输出
    n = size(points, 1);
    cellVertices = cell(n, 1);
    
    % 矩形多边形
    rectPoly = polyshape([rect(1), rect(2), rect(2), rect(1)], ...
                         [rect(3), rect(3), rect(4), rect(4)]);
    
    % 处理每个原始点
    for i = 1:n
        idx = C{i};
        verts = V(idx, :);
        
        % 移除无限点
        verts = verts(all(isfinite(verts), 2), :);
        
        if size(verts, 1) >= 3
            % 排序
            try
                k = convhull(verts(:,1), verts(:,2));
                verts = verts(k(1:end-1), :);
            catch
            end
            
            % 裁剪
            vorPoly = polyshape(verts);
            clipped = intersect(vorPoly, rectPoly);
            
            if clipped.NumRegions > 0
                % 取主区域
                cellVertices{i} = clipped.Vertices;
                
                % 边界约束
                v = cellVertices{i};
                v(:,1) = min(max(v(:,1), rect(1)), rect(2));
                v(:,2) = min(max(v(:,2), rect(3)), rect(4));
                cellVertices{i} = unique(v, 'rows', 'stable');
            end
        end
        
        % 确保至少有3个点
        if isempty(cellVertices{i}) || size(cellVertices{i}, 1) < 3
            eps = 1e-10;
            cellVertices{i} = [
                rect(1), rect(3);
                rect(2), rect(3);
                rect(2), rect(4);
                rect(1), rect(4)
            ];
        end
    end
end


