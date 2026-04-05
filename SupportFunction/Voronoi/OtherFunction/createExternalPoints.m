function extPoints = createExternalPoints(rect)
    % 创建外部点
    xmin = rect(1); xmax = rect(2);
    ymin = rect(3); ymax = rect(4);
    
    width = xmax - xmin;
    height = ymax - ymin;
    margin = max(width, height) * 2;
    
    % 简单的外部点：四个角+四边中点
    extPoints = [
        xmin - margin, ymin - margin;  % 左下
        (xmin + xmax)/2, ymin - margin; % 下中
        xmax + margin, ymin - margin;  % 右下
        xmax + margin, (ymin + ymax)/2; % 右中
        xmax + margin, ymax + margin;  % 右上
        (xmin + xmax)/2, ymax + margin; % 上中
        xmin - margin, ymax + margin;  % 左上
        xmin - margin, (ymin + ymax)/2  % 左中
    ];
end
