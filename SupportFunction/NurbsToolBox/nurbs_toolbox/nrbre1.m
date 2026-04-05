% 输入：控制点；节点向量；定点（u_0,v_0）

% 控制点矩阵

pnts2 = zeros(3,5,5); 
pnts2(:,:,1) = [ 10.0  13.0  15.0  18.0 20.0;     % x
                0.0  0.0  0.0  0.0  0.0;     % y 
                2.0  2.0  7.0  7.0  8.0     % z 
                ];    
pnts2(:,:,2) = [ 10.0  13.0  15.0  18.0 20.0; 
                3.0  3.0  3.0  3.0  3.0; 
                0.0  0.0  5.0  5.0  7.0
               ]; 
 
pnts2(:,:,3) = [ 10.0  13.0  15.0  18.0 20.0; 
                5.0  5.0  5.0  5.0  5.0; 
                0.0  0.0  5.0  5.0  7.0
                ]; 
 
pnts2(:,:,4) = [ 10.0  13.0  15.0  18.0 20.0; 
                8.0  8.0  8.0  8.0  8.0; 
                5.0  5.0  8.0  8.0 10.0
                ]; 
 
pnts2(:,:,5) = [ 10.0  13.0  15.0  18.0 20.0; 
               10.0 10.0 10.0 10.0 10.0; 
                5.0  5.0  8.0  8.0 10.0
                ]; 


% 节点向量
knots_u = [0 0 0 1/3 2/3 1 1 1]; % knots along u 
knots_v = [0 0 0 1/3 2/3 1 1 1]; % knots along v 
%定点（u_0,v_0）
u0=0.5;%假设u0为0.5
v0=0.5;%假设v0为0.5

% 创建 NURBS 曲面对象
nurbs_surface = nrbmak(pnts2, {knots_u, knots_v});

% 计算NURBS曲面的导数
 nurbs_deriv= nrbderiv(nurbs_surface);

% 计算在(u0, v0)处的偏导数
[~,jac] = nrbdeval(nurbs_surface, nurbs_deriv, [u0; v0]);
u_deriv=jac{1};
v_deriv=jac{2};
% 计算第一基本形式的组成部分
E0= dot(u_deriv, u_deriv);
F0= dot(u_deriv, v_deriv);
G0= dot(v_deriv, v_deriv);

% 显示结果
fprintf('在(u0, v0) = (%.2f, %.2f)处，第一基本形式的组成部分为:\n', u0, v0);
fprintf('E = %.4f\n', E0);
fprintf('F = %.4f\n', F0);
fprintf('G = %.4f\n', G0);

% 定义参数化变量
%syms u v;

% 计算曲面在给定参数值的位置和偏导数
%[xyz_uv, ~] = nrbeval(nurbs_surface, {u v});

% 在点 (u0, v0) 处计算第一基本形式的各个分量
%E0 = dot(subs(diff(xyz_uv, u), {u, v}, {u0, v0}), subs(diff(xyz_uv, u), {u, v}, {u0, v0}));%E 系数在参数点 (u0, v0) 处的值
%F0 = dot(subs(diff(xyz_uv, u), {u, v}, {u0, v0}), subs(diff(xyz_uv, v), {u, v}, {u0, v0}));%F 系数在参数点 (u0, v0) 处的值
%G0 = dot(subs(diff(xyz_uv, v), {u, v}, {u0, v0}), subs(diff(xyz_uv, v), {u, v}, {u0, v0}));%G 系数在参数点 (u0, v0) 处的值

% 计算第一基本形式系数矩阵特征值lamda1，lamda2
lamda1=(E0+G0-sqrt((E0-G0)^2+4*F0^2))/2;
lamda2=(E0+G0+sqrt((E0-G0)^2+4*F0^2))/2;

% 创建新的参数化变量 w 和 r
syms u v;
syms  w r

%重新参数化，将u，v重新参数化为w，r，取重新参数化u0，vo为w0，r0
u=u0+((w-w0)*(sqrt((lamda1-G0)^2+F0^2)/sqrt(lamda1))-(r-r0)*(sqrt((lamda2-G0)^2+F0^2)/sqrt(lamda2)))/(lamda1-lamda2);
v=v0+((lamda2-G0)*(w-w0)*(sqrt((lamda1-G0)^2+F0^2)/sqrt(lamda1))-(lamda1-G0)*(r-r0)*(sqrt((lamda2-G0)^2+F0^2)/sqrt(lamda2)))/((lamda2-lamda1)*F0);

% 将 u 和 v 替换回原始的 NURBS 曲面参数化方程中
xyz_wr = subs(xyz_uv, {u, v}, {w, r});%subs

E1 = dot(subs(diff(xyz_wr, w), {w, r}, {w0, r0}), subs(diff(xyz_wr, w), {w, r}, {w0, r0}));%E 系数在参数点 (w0, r0) 处的值
F1 = dot(subs(diff(xyz_wr, w), {w, r}, {w0, r0}), subs(diff(xyz_wr, r), {w, r}, {w0, r0}));%F 系数在参数点 (w0, r0) 处的值
G1 = dot(subs(diff(xyz_wr, r), {w, r}, {w0, r0}), subs(diff(xyz_wr, r), {w, r}, {w0, r0}));%G 系数在参数点 (w0, r0) 处的值，w0，r0取值

% 计算范数，与给定误差a,比较得到w,r的取值范围
Frob(w,r)=(E1-1)^2+2*F1^2+(G1-1)^2;
eqn =Frob(w,r)<= a;
range = solve(eqn, w, r, 'Real', true);

disp(range);