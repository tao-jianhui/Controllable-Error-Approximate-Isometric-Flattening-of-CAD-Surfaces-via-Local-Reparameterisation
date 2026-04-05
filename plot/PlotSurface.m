%在不同的t对应的文件夹下运行
clear
clc

load("mixed_points.mat")
load("final_PolyCells.mat")
load("..\data\nrb_surface.mat")

% 升阶避免次数不够
nrb_surface = nrbdegelev1(nrb_surface, [2, 2]);
% 计算 NURBS 曲面的一阶导数和二阶导数
[nurbs_d1, nurbs_d2] = nrbderiv1(nrb_surface);

%加载棋盘格图片
img = imread("..\..\chessboard.png");

img_rgb = repmat(img, [1, 1, 3]);

% 将图片的像素值映射到 [0, 1] 范围
img_normalized = double(img_rgb) / 255;
img_normalized = repmat(img_normalized, [8, 8, 1]);
% 降采样因子
downsampleFactor = 4;

% 进行降采样
img_normalized = img_normalized(1:downsampleFactor:size(img_normalized, 1), 1:downsampleFactor:size(img_normalized, 2), :);

[height, width, ~] = size(img_normalized);  % 获取图像的高度、宽度



length_n = size(mixed_points, 1);
K_cell = zeros(length_n, 4);
L_cell = zeros(length_n, 4);

for i = 1:length_n
    ui = mixed_points(i, 1);
    vi = mixed_points(i, 2);
    [K_cell(i,:), L_cell(i,:)] = calculate_coefficient_uvwr(ui,vi,nrb_surface,nurbs_d1);

end
WR_cell = zeros(length_n, 2);
% PC映射到wr参数域【WC,RC】
WC = 0;
RC = 0;
PC = [0.1, 0.5];
for i = 1:length_n
    ui = mixed_points(i, 1);
    vi = mixed_points(i, 2);
    % 将P1映射到PC对应的wr参数域
    WR_cell(i,1) = WC + K_cell(i,1) .* (ui - PC(1)) + K_cell(i,2) .* (vi - PC(2));
    WR_cell(i,2) = RC + K_cell(i,3) .* (ui - PC(1)) + K_cell(i,4) .* (vi - PC(2));
end

u_p = cell(length_n, 1);
v_p = cell(length_n, 1);


for i = 1:length_n
    ui = mixed_points(i, 1);
    vi = mixed_points(i, 2);

    % 把UV参数[0,1]区间通过P1映射到wr参数上
    lu_P1 = [WR_cell(i,1) + K_cell(i,1) .* (0 - ui) + K_cell(i,2) .* (1 - vi), WR_cell(i,2) + K_cell(i,3) .* (0 - ui) + K_cell(i,4) .* (1 - vi)]; % leftup
    ru_P1 = [WR_cell(i,1) + K_cell(i,1) .* (1 - ui) + K_cell(i,2) .* (1 - vi), WR_cell(i,2) + K_cell(i,3) .* (1 - ui) + K_cell(i,4) .* (1 - vi)];
    ld_P1 = [WR_cell(i,1) + K_cell(i,1) .* (0 - ui) + K_cell(i,2) .* (0 - vi), WR_cell(i,2) + K_cell(i,3) .* (0 - ui) + K_cell(i,4) .* (0 - vi)];
    rd_P1 = [WR_cell(i,1) + K_cell(i,1) .* (1 - ui) + K_cell(i,2) .* (0 - vi), WR_cell(i,2) + K_cell(i,3) .* (1 - ui) + K_cell(i,4) .* (0 - vi)]; % rightdown
    wr_P1 = [lu_P1; ru_P1; rd_P1; ld_P1; lu_P1];

    % 计算P1邻域范围内的图像
    w_range_1 = [min(wr_P1(:, 1)), max(wr_P1(:, 1))];
    r_range_1 = [min(wr_P1(:, 2)), max(wr_P1(:, 2))];

    % 创建点与rgb值对应数组
    w_p_1 = linspace(w_range_1(1), w_range_1(2), width);
    r_p_1 = linspace(r_range_1(1), r_range_1(2), height);

    w_matrix_p_1 = repmat(w_p_1, height, 1);
    r_matrix_p_1 = repmat(r_p_1', 1, width);

    u_points = ui + L_cell(i,1) .* (w_matrix_p_1 - WR_cell(i,1)) + L_cell(i,2) .* (r_matrix_p_1 - WR_cell(i,2));
    v_points = vi + L_cell(i,3) .* (w_matrix_p_1 - WR_cell(i,1)) + L_cell(i,4) .* (r_matrix_p_1 - WR_cell(i,2));

    u_p{i} = max(0, min(1, u_points));
    v_p{i} = max(0, min(1, v_points));
end


figure
hold on
axis equal
nrbplot(nrb_surface,[50,50])

for i = 1:length_n
    % 获取当前网格点的u,v坐标（保持矩阵形式）
    u_matrix = u_p{i};
    v_matrix = v_p{i};
    [rows, cols] = size(u_matrix);
    
    % 获取多边形边界
    uspan1 = final_PolyCells{i}(:,1);
    vspan1 = final_PolyCells{i}(:,2);
    poly_u = [uspan1; uspan1(1)];
    poly_v = [vspan1; vspan1(1)];
    
    % 预分配结果数组（估计大小）
    max_points = rows * cols;
    all_points_x = zeros(max_points, 1);
    all_points_y = zeros(max_points, 1);
    all_points_z = zeros(max_points, 1);
    all_colors = zeros(max_points, 3);
    
    point_counter = 0;
    
    % 逐行处理
    for r = 1:rows
        % 当前行的u,v坐标
        u_row = u_matrix(r, :);
        v_row = v_matrix(r, :);
        
        % 判断当前行的点是否在多边形内
        in_mask_row = inpolygon(u_row, v_row, poly_u, poly_v);
        n_points_row = sum(in_mask_row);
        
        % 如果没有点在多边形内，跳过当前行
        if n_points_row == 0
            continue;
        end
        
        % 获取多边形内的点坐标
        u_inside_row = u_row(in_mask_row);
        v_inside_row = v_row(in_mask_row);
        
        % 提取当前行的颜色（直接从原始图像矩阵获取）
        % 注意：假设img_normalized的维度与u_matrix/v_matrix匹配
        color_indices = find(in_mask_row);  % 在当前行中的列索引
        RGB_row = zeros(n_points_row, 3);
        
        for c_idx = 1:n_points_row
            c = color_indices(c_idx);
            if size(img_normalized, 3) == 3  % RGB图像
                RGB_row(c_idx, :) = img_normalized(r, c, :);
            else  % 灰度图像或其他格式
                RGB_row(c_idx, :) = repmat(img_normalized(r, c), 1, 3);
            end
        end
        
        % 计算NURBS曲面上的点（当前行）
        [points_row, ws_row] = nrbeval(nrb_surface, {u_inside_row(:)', v_inside_row(:)'});
        
        % 处理当前行的计算结果
        ws_diag = diag(reshape(ws_row, [n_points_row, n_points_row]));
        
        % 计算坐标
        points_x_row = diag(reshape(points_row(1,:,:), [n_points_row, n_points_row])) ./ ws_diag;
        points_y_row = diag(reshape(points_row(2,:,:), [n_points_row, n_points_row])) ./ ws_diag;
        points_z_row = diag(reshape(points_row(3,:,:), [n_points_row, n_points_row])) ./ ws_diag;
        
        % 存储结果
        idx = point_counter + (1:n_points_row);
        all_points_x(idx) = points_x_row;
        all_points_y(idx) = points_y_row;
        all_points_z(idx) = points_z_row;
        all_colors(idx, :) = RGB_row;
        
        point_counter = point_counter + n_points_row;
    end
    
    % 裁剪到实际大小
    all_points_x = all_points_x(1:point_counter);
    all_points_y = all_points_y(1:point_counter);
    all_points_z = all_points_z(1:point_counter);
    all_colors = all_colors(1:point_counter, :);
    
    % 绘制当前多边形内的点
    if point_counter > 0
        scatter3(all_points_x, all_points_y, all_points_z, 1, all_colors, 'filled');
    end
end