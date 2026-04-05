% 方法1：使用fileread读取整个文件
filename = '1.txt';
text = fileread(filename);

% 去除所有换行符和回车符
text = strrep(text, sprintf('\n'), '');  % 换行符
text = strrep(text, sprintf('\r'), '');  % 回车符

% 去除所有空格
text = strrep(text, ' ', '');

% 保存结果
fid = fopen('1.txt', 'w');
fwrite(fid, text);
fclose(fid);