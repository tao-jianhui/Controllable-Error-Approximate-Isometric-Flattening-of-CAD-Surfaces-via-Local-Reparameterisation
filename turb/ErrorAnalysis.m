clear
clc

load("final_PolyCells.mat");
load("mixed_points.mat");
load("mixed_r_all.mat")
load("..\data\nrb_surface.mat")

% 升阶避免次数不够
nrb_surface = nrbdegelev1(nrb_surface, [2, 2]);
% 计算 NURBS 曲面的一阶导数和二阶导数
[nurbs_d1, nurbs_d2] = nrbderiv1(nrb_surface);

n_points = size(mixed_points, 1);
% 预先估计总误差点数（可选，用于预分配内存）
total_estimated_errors = 0;
for i = 1:n_points
    total_estimated_errors = total_estimated_errors + size(final_PolyCells{i}, 1);
end

% 初始化一个向量来存储所有误差值
all_errors = zeros(total_estimated_errors, 1);
error_index = 1;

for i = 1:n_points
    vertex = final_PolyCells{i};
    u0 = mixed_points(i, 1);
    v0 = mixed_points(i, 2);
    [k, ~] = calculate_coefficient_uvwr(u0, v0, nrb_surface, nurbs_d1);
    n_vertex = size(vertex, 1);
    
    for j = 1:n_vertex
        ut = vertex(j, 1);
        vt = vertex(j, 2);
        error1 = calculate_error_at_uv(ut, vt, u0, v0, nrb_surface, nurbs_d1, nurbs_d2, k);
        all_errors(error_index) = error1;
        error_index = error_index + 1;
    end
end



% 直接计算最小值、最大值和平均值
min_val = min(all_errors);
max_val = max(all_errors);
avg_val = mean(all_errors);

% 显示结果
fprintf('误差统计结果：\n');
fprintf('===========================\n');
fprintf('最小值： %.6e\n', min_val);
fprintf('最大值： %.6e\n', max_val);
fprintf('平均值： %.6e\n', avg_val);
fprintf('中位数： %.6e\n', median(all_errors));
fprintf('样本总数： %d\n', length(all_errors));
fprintf('===========================\n');

% clear
% clc
% 
% load("final_PolyCells.mat");
% load("mixed_points.mat");
% load("mixed_r_all.mat")
% load("..\data\nrb_surface.mat")
% 
% % 升阶避免次数不够
% nrb_surface = nrbdegelev1(nrb_surface, [2, 2]);
% % 计算 NURBS 曲面的一阶导数和二阶导数
% [nurbs_d1, nurbs_d2] = nrbderiv1(nrb_surface);
% 
% n_points=size(mixed_points,1);
% error_all=cell(n_points,1);
% 
% 
% for i=1:n_points
%     vertex=final_PolyCells{i};
%     u0=mixed_points(i,1);
%     v0=mixed_points(i,2);
%     [k, ~] = calculate_coefficient_uvwr(u0,v0,nrb_surface,nurbs_d1);
%     n_vertex=size(vertex,1);
%     error_vertex=zeros(n_vertex,1);
%     for j=1:n_vertex
%         ut=vertex(j,1);
%         vt=vertex(j,2);
%         error1=calculate_error_at_uv(ut,vt,u0,v0,nrb_surface,nurbs_d1,nurbs_d2,k);
%         error_vertex(j)=error1;
%     end
% 
%     error_all{i}=error_vertex;
% 
% end
% 
% 
% 
% 
% C=error_all;
% max_val = -inf;  % 初始化为负无穷
% num=0;
% for i = 1:numel(C)
%     current_max = max(C{i}(:));  % 展平后取最大值
% 
% 
%     if current_max > max_val
%         max_val = current_max;
%     end
% end
