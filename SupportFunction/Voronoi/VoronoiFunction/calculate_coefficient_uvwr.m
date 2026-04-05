
%计算uv到wr的变换系数coefficient1和wr到uv的变换系数coefficient2

function [coefficient1, coefficient2] = calculate_coefficient_uvwr(u0,v0,nrb_surface,nurbs_d1)

[~,jac] = nrbdeval1(nrb_surface, nurbs_d1, {u0, v0});
ru=jac{1}; %ru
rv=jac{2}; %rv



% 计算第一基本形式的组成部分
E= dot(ru, ru);
F= dot(ru, rv);
G= dot(rv, rv);


% 计算特征分解
I = [E, F; F, G];
[Q, D] = eig(I);  
sqrtD = sqrt(D);
M = Q * sqrtD;
invM = diag(1./sqrt(diag(D))) * Q';

a11=M(1,1);
a12=M(2,1);
a21=M(1,2);
a22=M(2,2);

b11=invM(1,1);
b12=invM(2,1);
b21=invM(1,2);
b22=invM(2,2);


coefficient1 = [a11, a12, a21, a22];
coefficient2 = [b11, b12, b21, b22];
end


