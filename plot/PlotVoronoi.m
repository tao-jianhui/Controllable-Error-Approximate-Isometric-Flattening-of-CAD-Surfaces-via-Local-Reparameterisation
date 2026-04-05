clear
clc

load("final_PolyCells.mat")
load("mixed_points.mat")


figure 
hold on
for i=1:size(mixed_points,1)
    vertex=final_PolyCells{i};
    plot(vertex(:,1),vertex(:,2),"k");
end

scatter(mixed_points(:,1), mixed_points(:,2), 10, 'r', '.');

axis equal
xlim([0,1]);
ylim([0,1]);

