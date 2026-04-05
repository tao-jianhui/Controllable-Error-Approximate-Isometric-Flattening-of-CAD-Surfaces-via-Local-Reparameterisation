%% B样条曲面解析 - 单文件处理，按固定顺序解析
clear; clc;

% 1. 设置文件名 - 每次运行前修改这里
filename = 'turb.txt';  % <<<<<< 每次修改这个文件名即可

% 2. 读取文件
fid = fopen(filename, 'r');
if fid == -1
    error('无法打开文件: %s', filename);
end

str = fgetl(fid);
fclose(fid);

fprintf('正在解析文件: %s\n', filename);

%% 3. 使用正则表达式按固定顺序解析

% 3.1 提取次数 (U方向和V方向)
tokens = regexp(str, 'B_SPLINE_SURFACE_WITH_KNOTS\(''[^'']*'',(\d+),(\d+),', 'tokens');
p = str2double(tokens{1}{1});
q = str2double(tokens{1}{2});

% 3.2 提取控制点矩阵
matrix_pattern = '\(\(.*?\)\)';
matrix_str = regexp(str, matrix_pattern, 'match');
matrix_str = matrix_str{1};

% 按行分割
row_pattern = '\(#[^)]+\)';
rows = regexp(matrix_str, row_pattern, 'match');

% 初始化控制点矩阵
controlPointsIdx = [];
numRows = length(rows);

% 提取每行的控制点编号
for i = 1:numRows
    cp_row = regexp(rows{i}, '#(\d+)', 'tokens');
    cp_row = cellfun(@(x) str2double(x{1}), cp_row);
    controlPointsIdx = [controlPointsIdx; cp_row];
end

%% 3.3 按固定顺序提取 .UNSPECIFIED.,.F.,.F.,.F., 后面的4个括号内容

% 找到 .UNSPECIFIED.,.F.,.F.,.F., 之后的内容
pattern_start = '\.UNSPECIFIED\.,\.F\.,\.F\.,\.F\.,';
start_idx = regexp(str, pattern_start, 'end');
if isempty(start_idx)
    error('无法找到起始位置');
end

% 提取后面的所有括号内容
remaining_str = str(start_idx+1:end);
bracket_pattern = '\(([^)]+)\)';
brackets = regexp(remaining_str, bracket_pattern, 'tokens');

% 按顺序提取四个括号的内容
if length(brackets) >= 4
    % 第一个括号: U方向重节点信息
    u_multi_str = brackets{1}{1};
    u_multi_vals = strsplit(u_multi_str, ',');
    uMultiplicity = cellfun(@(x) str2double(strtrim(x)), u_multi_vals);
    
    % 第二个括号: V方向重节点信息
    v_multi_str = brackets{2}{1};
    v_multi_vals = strsplit(v_multi_str, ',');
    vMultiplicity = cellfun(@(x) str2double(strtrim(x)), v_multi_vals);
    
    % 第三个括号: U方向节点向量（去重后）
    u_knot_str = brackets{3}{1};
    u_vals = strsplit(u_knot_str, ',');
    uKnots = cellfun(@(x) str2double(strtrim(x)), u_vals);
    
    % 第四个括号: V方向节点向量（去重后）
    v_knot_str = brackets{4}{1};
    v_vals = strsplit(v_knot_str, ',');
    vKnots = cellfun(@(x) str2double(strtrim(x)), v_vals);
else
    error('无法提取完整的4个括号内容');
end

%% 4. 验证数据一致性
fprintf('\n========== 数据一致性验证 ==========\n');

% 验证U方向
fprintf('U方向: 重节点信息长度=%d, 节点向量长度=%d\n', ...
    length(uMultiplicity), length(uKnots));
if length(uMultiplicity) == length(uKnots)
    fprintf('✓ U方向重节点信息与节点向量长度匹配\n');
else
    fprintf('✗ U方向长度不匹配!\n');
end

% 验证V方向
fprintf('V方向: 重节点信息长度=%d, 节点向量长度=%d\n', ...
    length(vMultiplicity), length(vKnots));
if length(vMultiplicity) == length(vKnots)
    fprintf('✓ V方向重节点信息与节点向量长度匹配\n');
else
    fprintf('✗ V方向长度不匹配!\n');
end

%% 5. 重构完整节点向量（带重复节点）
uKnotsFull = [];
for i = 1:length(uKnots)
    uKnotsFull = [uKnotsFull, repmat(uKnots(i), 1, uMultiplicity(i))];
end

vKnotsFull = [];
for i = 1:length(vKnots)
    vKnotsFull = [vKnotsFull, repmat(vKnots(i), 1, vMultiplicity(i))];
end

%% 6. 显示解析结果
fprintf('\n========== 解析结果 ==========\n');
fprintf('文件名: %s\n', filename);
fprintf('U方向次数 (p): %d\n', p);
fprintf('V方向次数 (q): %d\n', q);
fprintf('控制点矩阵大小: %d x %d\n', size(controlPointsIdx,1), size(controlPointsIdx,2));
fprintf('\n');

fprintf('【U方向信息】\n');
fprintf('重节点信息: ');
fprintf('%d ', uMultiplicity);
fprintf('\n');
fprintf('去重节点向量 (长度=%d):\n', length(uKnots));
fprintf('  ');
fprintf('%.6f ', uKnots);
fprintf('\n');
fprintf('完整节点向量 (带重复, 长度=%d):\n', length(uKnotsFull));
fprintf('  ');
fprintf('%.6f ', uKnotsFull);
fprintf('\n\n');

fprintf('【V方向信息】\n');
fprintf('重节点信息: ');
fprintf('%d ', vMultiplicity);
fprintf('\n');
fprintf('去重节点向量 (长度=%d):\n', length(vKnots));
fprintf('  ');
fprintf('%.6f ', vKnots);
fprintf('\n');
fprintf('完整节点向量 (带重复, 长度=%d):\n', length(vKnotsFull));
fprintf('  ');
fprintf('%.6f ', vKnotsFull);
fprintf('\n\n');

fprintf('【控制点矩阵】\n');
disp(controlPointsIdx);

fprintf('\n===============================\n');

%% 7. 工作区变量说明
% p, q              - U/V方向次数
% controlPointsIdx  - 控制点索引矩阵
% uMultiplicity     - U方向重节点信息 (从第一个括号)
% vMultiplicity     - V方向重节点信息 (从第二个括号)
% uKnots            - U方向节点向量，去重后 (从第三个括号)
% vKnots            - V方向节点向量，去重后 (从第四个括号)
% uKnotsFull        - U方向完整节点向量（带重复）
% vKnotsFull        - V方向完整节点向量（带重复）

%% 8. 保存到结构体
bspline_surface = struct();
bspline_surface.filename = filename;
bspline_surface.p = p;
bspline_surface.q = q;
bspline_surface.controlPointsIdx = controlPointsIdx;
bspline_surface.uMultiplicity = uMultiplicity;
bspline_surface.vMultiplicity = vMultiplicity;
bspline_surface.uKnots = uKnots;
bspline_surface.vKnots = vKnots;
bspline_surface.uKnotsFull = uKnotsFull;
bspline_surface.vKnotsFull = vKnotsFull;
bspline_surface.parseTime = datestr(now);

fprintf('\n解析完成！结构体 bspline_surface 已创建\n');