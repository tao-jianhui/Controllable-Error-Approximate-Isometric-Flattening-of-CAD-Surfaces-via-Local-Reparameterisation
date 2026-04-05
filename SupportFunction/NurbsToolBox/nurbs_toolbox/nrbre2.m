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
%定点（u0,v0）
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

% 计算第一基本形式系数矩阵特征值lamda1，lamda2
lamda1=(E0+G0-sqrt((E0-G0)^2+4*F0^2))/2;
lamda2=(E0+G0+sqrt((E0-G0)^2+4*F0^2))/2;

% 显示结果
fprintf('在(u0, v0) = (%.2f, %.2f)处，第一基本形式的组成部分为:\n', u0, v0);
fprintf('E = %.4f\n', E0);
fprintf('F = %.4f\n', F0);
fprintf('G = %.4f\n', G0);
fprintf('lamda1 = %.4f\n', lamda1)
fprintf('lamda2 = %.4f\n', lamda2);

%取（w，r）参数平面上的一条直线，如w=0.5采样200个点
%假设（w0,r0）=（0.5，0.5）
rsn=200;%r方向上的采样点数量
r_sample=linspace(0,1,rsn);
w_line1=0.5*ones(1,rsn);
w0=0.5;
r0=0.2;

%重新参数化（w，r）➡（u,v）
u=u0+((w_line1-w0)*(sqrt((lamda1-G0)^2+F0^2)/sqrt(lamda1))-(r_sample-r0)*(sqrt((lamda2-G0)^2+F0^2)/sqrt(lamda2)))/(lamda1-lamda2);
v=v0+((lamda2-G0)*(w_line1-w0)*(sqrt((lamda1-G0)^2+F0^2)/sqrt(lamda1))-(lamda1-G0)*(r_sample-r0)*(sqrt((lamda2-G0)^2+F0^2)/sqrt(lamda2)))/((lamda2-lamda1)*F0);


uv = [u; v];
curve_points=zeros(3,rsn);
%重新映射到曲面，绘制出图形
for i=1:rsn
curve_points(:,i) = nrbeval(nurbs_surface,uv(:,i)) ;
end

hold on
nrbplot(nurbs_surface,[40,40])

hold on
plot3(curve_points(1,:), curve_points(2,:), curve_points(3,:), 'b');
%scatter3(curve_points(1,:), curve_points(2,:), curve_points(3,:), 'b');
