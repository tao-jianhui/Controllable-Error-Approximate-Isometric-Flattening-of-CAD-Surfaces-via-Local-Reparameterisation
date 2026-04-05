function normalized_surface = NormalizeSurfaces(surface, target_size)
% surfaces: 曲面结构体数组或单元数组
% target_size: 目标包围盒大小（如1.0）

normalized_surface = surface;

val = surface.coefs;

% 提取所有控制点坐标
coords = val(1:3, :, :);

% 计算当前包围盒
min_coords = [min(coords(1, :, :), [], 'all'), ...
    min(coords(2, :, :), [], 'all'), ...
    min(coords(3, :, :), [], 'all')];

max_coords = [max(coords(1, :, :), [], 'all'), ...
    max(coords(2, :, :), [], 'all'), ...
    max(coords(3, :, :), [], 'all')];

% 计算当前尺寸
current_size = max_coords - min_coords;
max_dim = max(current_size);

if max_dim > 0
    % 缩放因子
    scale_factor = target_size / max_dim;

    % 先平移到中心，再缩放，再平移到原点
    center = (min_coords + max_coords) / 2;

    % 创建缩放后的曲面
    val_norm = val;

    % 平移所有点到中心
    val_norm(1, :, :) = val(1, :, :) - center(1);
    val_norm(2, :, :) = val(2, :, :) - center(2);
    val_norm(3, :, :) = val(3, :, :) - center(3);

    % 缩放
    val_norm(1:3, :, :) = val_norm(1:3, :, :) * scale_factor;

    normalized_surface.coefs = val_norm;
else
    normalized_surface.coefs = val;
end
end
