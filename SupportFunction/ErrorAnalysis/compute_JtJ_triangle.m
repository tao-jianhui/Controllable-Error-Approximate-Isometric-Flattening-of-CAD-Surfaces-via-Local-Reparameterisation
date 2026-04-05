function JtJ = compute_JtJ_triangle(p1, p2, p3, uv1, uv2, uv3)
% 计算三角形上的 J^T*J (第一基本形式矩阵)
% 输入:
%   p1, p2, p3: 三维顶点坐标 [x, y, z]
%   uv1, uv2, uv3: 二维UV坐标 [u, v]
% 输出:
%   JtJ: 2x2的第一基本形式矩阵 J^T*J

% Step 1: 计算二维边向量
a = uv2 - uv1;  % [Δu, Δv]
b = uv3 - uv1;  % [Δu, Δv]

% 构建A矩阵 (2×2)
A = [a', b'];  % 每列是一个边向量

% Step 2: 计算三维边向量
P1 = p2 - p1;
P2 = p3 - p1;

% Step 3: 计算M_3D = B^T*B
E = dot(P1, P1);
F = dot(P1, P2);
G = dot(P2, P2);
M3D = [E, F; F, G];

% Step 4: 计算A的逆矩阵
detA = det(A);
if abs(detA) < 1e-10
    error('三角形在参数域上退化，行列式太小');
end

A_inv = inv(A);

% Step 5: 计算 J^T*J = (A^{-1})^T * M3D * A^{-1}
JtJ = A_inv' * M3D * A_inv;

% 确保对称性（数值舍入可能导致微小不对称）
JtJ = (JtJ + JtJ') / 2;
end