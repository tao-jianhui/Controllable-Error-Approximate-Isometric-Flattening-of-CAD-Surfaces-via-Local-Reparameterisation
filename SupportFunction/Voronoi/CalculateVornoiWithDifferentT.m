%计算voronoi剖分
clear
clc

load("data\nrb_surface.mat");
% 升阶避免次数不够
nrb_surface = nrbdegelev1(nrb_surface, [2, 2]);
% 计算 NURBS 曲面的一阶导数和二阶导数
[nurbs_d1, nurbs_d2] = nrbderiv1(nrb_surface);
% 给定误差允许的范围 T0
T0 = 33; % 误差
rho0=0.3; % 初始区域半径
max_iter=100;
rect=[0,1,0,1];
num_initial_points=4;
initial_points = generate_initial_points(num_initial_points, rect);

parpool(4);
[final_points, final_PolyCells, mixed_points, mixed_r_all] = CalculateVoronoiMain(initial_points, rect, nrb_surface, nurbs_d1,nurbs_d2, T0, rho0, max_iter);
 delete(gcp('nocreate'));
