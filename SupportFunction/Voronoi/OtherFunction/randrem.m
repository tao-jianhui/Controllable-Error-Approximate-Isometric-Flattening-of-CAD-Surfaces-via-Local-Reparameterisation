% ---------- 局部函数：轮盘分零头 ----------
% 用于quotaPick.m 的辅助函数
function out = randrem(prob, rem)
    cum = cumsum(prob);
    out = zeros(size(prob));
    for r = 1:rem
        t = rand * cum(end);
        pick = find(cum >= t, 1, 'first');
        out(pick) = out(pick) + 1;
        cum = cum + prob;
    end
end