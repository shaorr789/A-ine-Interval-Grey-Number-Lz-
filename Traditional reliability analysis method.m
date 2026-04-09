%% 卫星姿态控制系统可靠度区间计算（基于表2数据）
function [result_table, subsystem_lambda] = traditional_reliability_analysis()
% TRADITIONAL_RELIABILITY_ANALYSIS 基于表2数据的传统可靠性分析方法
%   输出: 
%       result_table - 包含t=1至10年可靠度区间的表格
%       subsystem_lambda - 各子系统总失效率区间

%% 输入子系统参数（严格按表2定义）
% 初始化子系统cell数组
subsystem = cell(4,1);

% 子系统1参数 (状态3→2, 状态3→1)
subsystem{1} = { [0.003, 0.01];     % λ₁(2,1)
                 [0.0002, 0.0004]}; % λ₁(3,1)

% 子系统2参数 (状态4→3, 4→2, 4→1, 3→2)
subsystem{2} = { [0.005, 0.02];     % λ₂(4,3)
                 [0.0002, 0.001];   % λ₂(4,2)
                 [0.007, 0.016];    % λ₂(4,1)
                 [0.0003, 0.0004]}; % λ₂(3,2)

% 子系统3参数 (状态4→3, 4→2, 4→1, 3→2)
subsystem{3} = { [0.0016, 0.002];  % λ₃(4,3)
                 [0.001, 0.005];    % λ₃(4,2)
                 [0.0005, 0.001];   % λ₃(4,1)
                 [0.00005, 0.0003]};% λ₃(3,2)

% 子系统4参数 (状态2→1, 3→2, 3→1)
subsystem{4} = { [0.0007, 0.002];   % λ₄(2,1)
                 [0.0005, 0.002];   % λ₄(3,2)
                 [0.0003, 0.00054]};% λ₄(3,1)

%% 计算各子系统总失效率区间
subsystem_lambda = zeros(4,2); % 存储[min,max]
for i = 1:4
    % 计算总失效率下限（所有路径取下限值求和）
    lambda_min = sum(cellfun(@(x) x(1), subsystem{i}));
    
    % 计算总失效率上限（所有路径取上限值求和）
    lambda_max = sum(cellfun(@(x) x(2), subsystem{i}));
    
    subsystem_lambda(i,:) = [lambda_min, lambda_max];
end

%% 系统可靠度计算
time = (1:10)';
R_lower = zeros(size(time));
R_upper = zeros(size(time));

for t_idx = 1:length(time)
    t = time(t_idx);
    
    % 系统可靠度下限 = exp(-∑λ_max*t)
    R_lower(t_idx) = exp(-sum(subsystem_lambda(:,2)) * t);
    
    % 系统可靠度上限 = exp(-∑λ_min*t)
    R_upper(t_idx) = exp(-sum(subsystem_lambda(:,1)) * t);
end

%% 结果输出表格
result_table = table(time, R_lower, R_upper, ...
    'VariableNames', {'time_year', 'Reliability_Lower', 'Reliability_Upper'});

%% 控制台打印结果
disp('卫星姿态控制系统可靠度区间（传统方法）：');
disp('===============================================');
disp('| time/year | 可靠度下限 | 可靠度上限 |');
disp('|-----------|------------|------------|');
for i = 1:height(result_table)
    fprintf('| %-9d | %-10.4f | %-10.4f |\n', ...
            result_table.time_year(i), ...
            result_table.Reliability_Lower(i), ...
            result_table.Reliability_Upper(i));
end
disp('===============================================');

%% 子系统失效率验证输出
fprintf('\n各子系统总失效率区间验证：\n');
disp('+----------+----------------+----------------+');
disp('| 子系统 | λ_min (year⁻¹) | λ_max (year⁻¹) |');
disp('+----------+----------------+----------------+');
for i = 1:4
    fprintf('|    %d     | %-14.4f | %-14.4f |\n', ...
            i, subsystem_lambda(i,1), subsystem_lambda(i,2));
end
disp('+----------+----------------+----------------+');
end