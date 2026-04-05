function points = generate_initial_points(num_points, rect)
    % 使用Halton序列生成低差异序列点集
    % num_points: 需要生成的点数
    % rect: [xmin, xmax, ymin, ymax] 矩形区域
    
    xmin = rect(1); xmax = rect(2);
    ymin = rect(3); ymax = rect(4);
    
    % 生成Halton序列点
    halton_points = zeros(num_points, 2);
    
    % 使用质数2和3作为Halton序列的基数（避免相关性）
    for i = 1:num_points
        halton_points(i, 1) = halton_sequence(i, 2);  % x坐标使用基数2
        halton_points(i, 2) = halton_sequence(i, 3);  % y坐标使用基数3
    end
    
    % 将Halton序列从[0,1]范围映射到矩形区域
    % 稍微缩小一点避免边界点
    scale_x = (xmax - xmin) * 0.95;
    scale_y = (ymax - ymin) * 0.95;
    offset_x = xmin + (xmax - xmin) * 0.025;
    offset_y = ymin + (ymax - ymin) * 0.025;
    
    points(:, 1) = halton_points(:, 1) * scale_x + offset_x;
    points(:, 2) = halton_points(:, 2) * scale_y + offset_y;
end

