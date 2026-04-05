clear
clc

load("error_dense.mat")
load("error_mid.mat")
load("error_rough.mat")

n_dense=size(error_dense,1);
n_mid=size(error_mid,1);
n_rough=size(error_rough,1);

maxrough=max(error_rough);
minrough=min(error_rough);
averagerough=mean(error_rough);

maxmid=max(error_mid);
minmid=min(error_mid);
averagemid=mean(error_mid);


maxdense=max(error_dense);
mindense=min(error_dense);
averagedense=mean(error_dense);


% 定义区间边界
edges = [0, 0.5, 0.8, 1, 2, 5, 10, 50, Inf];

% 进行区间划分
bin_indices1 = discretize(error_rough, edges);

% 统计每个区间的数量
counts1 = histcounts(bin_indices1, 1:length(edges));
k1=counts1/n_rough;

% 进行区间划分
bin_indices2 = discretize(error_mid, edges);

% 统计每个区间的数量
counts2 = histcounts(bin_indices2, 1:length(edges));
k2=counts2/n_mid;

% 进行区间划分
bin_indices3 = discretize(error_dense, edges);

% 统计每个区间的数量
counts3 = histcounts(bin_indices3, 1:length(edges));
k3=counts3/n_dense;