function value = halton_sequence(index, base)
    % 生成Halton序列中的第index个数，使用指定基数base
    % index: 序列索引（从1开始）
    % base: 基数（质数）
    
    i = index;
    f = 1;
    value = 0;
    
    while i > 0
        f = f / base;
        value = value + f * mod(i, base);
        i = floor(i / base);
    end
end