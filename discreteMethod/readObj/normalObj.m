clear
clc
[v, f] = readOBJ("wing.obj");

% 提取顶点坐标
vertices = v;

% 计算包围盒的最小值和最大值
min_vals = min(vertices, [], 1);  % 每列的最小值，对应x,y,z的最小值
max_vals = max(vertices, [], 1);  % 每列的最大值，对应x,y,z的最大值

% 计算包围盒中心和范围
center = (min_vals + max_vals) / 2;  % 包围盒中心
range_vals = max_vals - min_vals;    % 每个维度的范围

% 找到最大的范围作为统一的缩放因子
max_range = max(range_vals);  % 使用最大的维度范围来保持比例
k=10;

if max_range > 0
    % 等比例归一化到k*[0,1]区间
    % 方法1：基于最小值和最大范围（模型完全包含在k*[0,1]立方体内）
    vertices_normalized = k*(vertices - min_vals) / max_range;
    
    % 或者方法2：基于中心点（模型以原点为中心）
    % vertices_normalized = (vertices - center) / max_range;
else
    vertices_normalized = vertices;
end

writeOBJ("wing10.obj", vertices_normalized, f);

