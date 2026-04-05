function result = Binomial(n, k)
% 计算二项式系数
result = factorial(n) / (factorial(k) * factorial(n-k));
end