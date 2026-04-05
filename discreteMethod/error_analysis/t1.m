clear
clc
[v_uv, f_uv] = readOBJ("para10.obj");
[v_xyz,f_xyz] = readOBJ("10.obj");
n_f=size(f_xyz,1);
JTJ=cell(n_f,1);
error=zeros(n_f,1);
for i=1:n_f
    p1_index=f_xyz(i,1);
    p2_index=f_xyz(i,2);
    p3_index=f_xyz(i,3);

    p1_uv=v_uv(p1_index,1:2);
    p2_uv=v_uv(p2_index,1:2);
    p3_uv=v_uv(p3_index,1:2);

    p1_xyz=v_xyz(p1_index,:);
    p2_xyz=v_xyz(p2_index,:);
    p3_xyz=v_xyz(p3_index,:);

    A=compute_JJT_triangle(p1_xyz, p2_xyz, p3_xyz, p1_uv, p2_uv, p3_uv);



    JTJ{i} = A;
    error(i)=(A(1,1)-1)^2+2*(A(1,2))^2+(A(2,2)-1)^2;
end

MAXERROR=max(error);


