clear
clc
% 1. 读取整个文件
filename = '1.txt';
data = fileread(filename);

% 2. 使用一次正则表达式同时提取索引和坐标
% 模式：#索引=CARTESIAN_POINT('',(x,y,z));
pattern = '#(\d+)=CARTESIAN_POINT\(.*?\(([-\d.Ee+]+),([-\d.Ee+]+),([-\d.Ee+]+)\)';

% 提取匹配项
matches = regexp(data, pattern, 'tokens');

% 3. 初始化存储数组
num_points = length(matches);
indices = zeros(num_points, 1);
points = zeros(num_points, 3);
cpnt=zeros(length(matches),4);

% 4. 填充数据
for i = 1:num_points
    indices(i) = str2double(matches{i}{1});
    points(i, 1) = str2double(matches{i}{2});  % X
    points(i, 2) = str2double(matches{i}{3});  % Y
    points(i, 3) = str2double(matches{i}{4});  % Z
    cpnt(i,:) = str2double( matches{i});
end

% 5. 显示结果
disp(['共读取了 ', num2str(num_points), ' 个点']);
disp('索引和坐标数据：');

% 创建表格显示
T = table(indices, points(:,1), points(:,2), points(:,3), ...
    'VariableNames', {'Index', 'X', 'Y', 'Z'});
disp(T);

% 6. 按索引排序（如果需要）
% [sorted_indices, sort_idx] = sort(indices);
% indices = sorted_indices;
% points = points(sort_idx, :);


% numeric_matrix=zeros(length(matches),4);
% 
% for i=1:length(matches)
% raw = matches{i};
% 
% % 方法1：最简洁（推荐）
% numeric_matrix(i,:) = str2double(raw);  % raw 是 99×1 cell of strings/chars → 99×4 double
% end