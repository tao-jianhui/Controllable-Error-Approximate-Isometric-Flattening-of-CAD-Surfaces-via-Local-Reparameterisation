clear
clc
% 1. 加载控制点数据
load('cpnt.mat');  
load("bspline.mat")
% 2. 假设你的索引矩阵叫 idx_matrix，大小 l×m
 idx_matrix = bspline_surface.controlPointsIdx;
% 3. 构建查找表（加速）
% 方法：用索引直接定位
x_map = zeros(max(cpnt(:,1)), 1);
y_map = zeros(max(cpnt(:,1)), 1);
z_map = zeros(max(cpnt(:,1)), 1);

x_map(cpnt(:,1)) = cpnt(:,2);
y_map(cpnt(:,1)) = cpnt(:,3);
z_map(cpnt(:,1)) = cpnt(:,4);

% 4. 生成 4×l×m 矩阵
[l, m] = size(idx_matrix);
result = zeros(4, l, m);

% 填充坐标
result(1,:,:) = x_map(idx_matrix);  % x
result(2,:,:) = y_map(idx_matrix);  % y  
result(3,:,:) = z_map(idx_matrix);  % z
result(4,:,:) = 1;                  % 齐次坐标1

knots={bspline_surface.uKnotsFull,bspline_surface.vKnotsFull};
nrb1=nrbmak(result,knots);


nrb_surface=NormalizeSurfaces(nrb1, 0.5);
nrbplot(nrb_surface,[50,50])


nrb2iges(nrb_surface, '1.igs')
