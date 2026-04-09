function From_subsystem_affine_interval_Probility_to_system_reliability()

%说明：下面的代码可以直接从子系统状态概率的仿射形式，求解出系统的可靠度。
    % 主函数：计算卫星姿态控制系统在不同性能需求下的区间可靠度
    % 该函数会计算并显示从0.55-0.60到0.95-1.00性能需求区间的系统可靠度
   
    
    % 定义性能需求区间（来自图片表格，跳过0.50-0.55）
    demand_intervals = [
        0.55, 0.60;  % 需求区间1
        0.60, 0.65;  % 需求区间2
        0.65, 0.70;  % 需求区间3
        0.70, 0.75;  % 需求区间4
        0.75, 0.80;  % 需求区间5
        0.80, 0.85;  % 需求区间6
        0.85, 0.90;  % 需求区间7
        0.90, 0.95;  % 需求区间8
        0.95, 1.00   % 需求区间9
    ];
    
    % 初始化结果存储矩阵
    results = zeros(size(demand_intervals, 1), 4);
    
    % 计算开始提示
    fprintf('\n卫星姿态控制系统区间可靠度计算开始...\n');
    fprintf('------------------------------------\n');
    fprintf('需求区间  系统可靠度区间\n');
    fprintf('------------------------------------\n');
    
    % 遍历所有性能需求区间
    for i = 1:size(demand_intervals, 1)
        % 获取当前需求区间的下限和上限
        W_L = demand_intervals(i, 1);
        W_U = demand_intervals(i, 2);
        
        % 计算系统可靠度
        [sys_lower, sys_upper] = compute_system_reliability(W_L, W_U);
        
        % 存储结果并显示
        results(i, :) = [W_L, W_U, sys_lower, sys_upper];
        fprintf('%.2f-%.2f   [%.6f, %.6f]\n', ...
                W_L, W_U, sys_lower, sys_upper);
    end
    
    % 显示最终结果表格
    fprintf('\n最终系统区间可靠度表格:\n');
    fprintf('====================================================================\n');
    fprintf('W_L    W_U    reliability Lower limit    reliability Upper limit\n');
    fprintf('====================================================================\n');
    for i = 1:size(results, 1)
        fprintf('%-6.2f  %-6.2f       %-25.6f        %-25.6f\n', ...
                results(i, 1), results(i, 2), results(i, 3), results(i, 4));
    end
    fprintf('====================================================================\n');
end

function [sys_lower, sys_upper] = compute_system_reliability(W_L, W_U)
    % 计算给定性能需求下的系统区间可靠度
    % 输入：
    %   W_L - 性能需求下限
    %   W_U - 性能需求上限
    % 输出：
    %   sys_lower - 系统可靠度下限
    %   sys_upper - 系统可靠度上限
    
    % 1. 计算模块1的仿射区间可靠度
    [R1_affine, ~] = calculate_module1_affine_reliability(W_L, W_U);
    
    % 2. 计算模块2的仿射区间可靠度
    [R2_affine, ~] = calculate_module2_affine_reliability(W_L, W_U);
    
    % 3. 将仿射形式转换为区间形式
    R1_interval = affine_to_interval(R1_affine);
    R2_interval = affine_to_interval(R2_affine);
    
    % 4. 计算系统可靠度（两个模块可靠度的乘积区间）
    system_interval = interval_product(R1_interval, R2_interval);
    
    % 5. 返回系统可靠度的下限和上限
    sys_lower = system_interval(1);
    sys_upper = system_interval(2);
end

function [R_affine, R_str] = calculate_module1_affine_reliability(W_L, W_U)
    % 计算模块1（姿态确定子系统）的仿射区间可靠度
    % 输入：
    %   W_L - 性能需求下限
    %   W_U - 性能需求上限
    % 输出：
    %   R_affine - 模块1的仿射可靠度表达式
    %   R_str - 表达式的字符串形式
    
    % 定义符号变量 (a1-a5)
    syms a1 a2 a3 a4 a5
    
    % 子系统1（恒星传感器）的状态概率（仿射形式）
    % [故障状态, 部分降级状态, 完全正常状态]
    X = [
        0.0003050 - 0.0007445*a1 - 0.0008485*a2, ...  % 故障状态概率
        0.0012435 + 0.0007445*a1, ...                % 部分降级状态概率
        0.9984515 + 0.0008485*a2                     % 完全正常状态概率
    ];
    
    % 子系统2（太阳敏感器）的状态概率（仿射形式）
    % [故障状态, 低精度状态, 中精度状态, 高精度状态]
    Y = [
        0.01133355 - 0.0003930*a3 - 0.0073295*a4 - 0.0120990*a5, ... % 故障状态概率
        0.0005920 + 0.0003930*a3, ...                                % 低精度状态概率
        0.0122975 + 0.0073295*a4, ...                                % 中精度状态概率
        0.9757750 + 0.0120990*a5                                    % 高精度状态概率
    ];
    
    % 子系统1的性能水平区间（固定值）
    % [故障状态性能, 部分降级状态性能, 完全正常状态性能]的下限和上限
    X_L = [0, 0.58, 0.96];  % 性能下限
    X_U = [0, 0.62, 0.96];  % 性能上限
    
    % 子系统2的性能水平区间（固定值）
    % [故障状态性能, 低精度状态性能, 中精度状态性能, 高精度状态性能]的下限和上限
    Y_L = [0, 0.37, 0.57, 0.83];  % 性能下限
    Y_U = [0, 0.48, 0.57, 0.93];  % 性能上限
    
    % 计算所有状态组合（3个状态 * 4个状态 = 12种组合）
    num_combinations = length(X) * length(Y);
    P = sym('P', [1, num_combinations]);        % 状态组合概率
    Z_L = sym('Z_L', [1, num_combinations]);    % 组合性能下限
    Z_U = sym('Z_U', [1, num_combinations]);    % 组合性能上限
    
    % 填充状态组合信息
    idx = 1;
    for i = 1:length(X)
        for j = 1:length(Y)
            % 计算状态组合概率（两个子系统状态概率的乘积）
            P(idx) = X(i) * Y(j);
            
            % 计算状态组合性能区间（取两个子系统性能下限/上限的最小值）
            Z_L(idx) = min([X_L(i), Y_L(j)]);
            Z_U(idx) = min([X_U(i), Y_U(j)]);
            
            idx = idx + 1;
        end
    end
    
    % 计算模块可靠度（基于性能距离模型）
    R = 0;
    for s = 1:num_combinations
        % 性能距离超过需求下限的部分
        performance_excess = max(Z_U(s) - W_L, 0);
        
        % 性能不确定性和需求不确定性的组合
        uncertainty_range = max(Z_U(s) - Z_L(s) + (W_U - W_L), performance_excess);
        
        % 可靠性贡献 = 概率 * (性能超过部分 / 不确定性范围)
        R = R + P(s) * performance_excess / uncertainty_range;
    end
    
    % 简化表达式并转换为高精度数值形式（保留6位有效数字）
    R_affine = vpa(expand(R), 6);
    R_str = char(R_affine);
end

function [R_affine, R_str] = calculate_module2_affine_reliability(W_L, W_U)
    % 计算模块2（姿态控制子系统）的仿射区间可靠度
    % 输入：
    %   W_L - 性能需求下限
    %   W_U - 性能需求上限
    % 输出：
    %   R_affine - 模块2的仿射可靠度表达式
    %   R_str - 表达式的字符串形式
    
    % 定义符号变量 (a6-a10)
    syms a6 a7 a8 a9 a10
    
    % 子系统3（反作用轮）的状态概率（仿射形式）
    % [故障状态, 低性能状态, 中等性能状态, 高性能状态]
    S = [
        0.0007545 - 0.0019860*a6 - 0.0001960*a7 - 0.0024365*a8, ... % 故障状态概率
        0.0029840 + 0.0019860*a6, ...                              % 低性能状态概率
        0.0017930 + 0.0001960*a7, ...                              % 中等性能状态概率
        0.9944685 + 0.0024365*a8                                  % 高性能状态概率
    ];
    
    % 子系统4（磁力矩器）的状态概率（仿射形式）
    % [故障状态, 部分降级状态, 完全正常状态]
    D = [
        0.0004210 - 0.0007475*a9 - 0.000868*a10, ... % 故障状态概率
        0.0012475 + 0.0007475*a9, ...               % 部分降级状态概率
        0.9983315 + 0.0008685*a10                   % 完全正常状态概率
    ];
    
    % 子系统3的性能水平区间（固定值）
    % [故障状态性能, 低性能状态性能, 中等性能状态性能, 高性能状态性能]的下限和上限
    S_L = [0, 0.33, 0.58, 0.87];  % 性能下限
    S_U = [0, 0.33, 0.67, 0.94];  % 性能上限
    
    % 子系统4的性能水平区间（固定值）
    % [故障状态性能, 部分降级状态性能, 完全正常状态性能]的下限和上限
    D_L = [0, 0.59, 0.9];   % 性能下限
    D_U = [0, 0.59, 0.95];  % 性能上限
    
    % 计算所有状态组合（4个状态 * 3个状态 = 12种组合）
    num_combinations = length(S) * length(D);
    P = sym('P', [1, num_combinations]);        % 状态组合概率
    Z_L = sym('Z_L', [1, num_combinations]);    % 组合性能下限
    Z_U = sym('Z_U', [1, num_combinations]);    % 组合性能上限
    
    % 填充状态组合信息
    idx = 1;
    for k = 1:length(S)
        for g = 1:length(D)
            % 计算状态组合概率（两个子系统状态概率的乘积）
            P(idx) = S(k) * D(g);
            
            % 计算状态组合性能区间（取两个子系统性能下限/上限的最小值）
            Z_L(idx) = min([S_L(k), D_L(g)]);
            Z_U(idx) = min([S_U(k), D_U(g)]);
            
            idx = idx + 1;
        end
    end
    
    % 计算模块可靠度（基于性能距离模型）
    R = 0;
    for s = 1:num_combinations
        % 性能距离超过需求下限的部分
        performance_excess = max(Z_U(s) - W_L, 0);
        
        % 性能不确定性和需求不确定性的组合
        uncertainty_range = max(Z_U(s) - Z_L(s) + (W_U - W_L), performance_excess);
        
        % 可靠性贡献 = 概率 * (性能超过部分 / 不确定性范围)
        R = R + P(s) * performance_excess / uncertainty_range;
    end
    
    % 简化表达式并转换为高精度数值形式（保留6位有效数字）
    R_affine = vpa(expand(R), 6);
    R_str = char(R_affine);
end

function interval = affine_to_interval(R_affine)
    % 将仿射表达式转换为区间形式
    % 输入：
    %   R_affine - 仿射可靠度表达式
    % 输出：
    %   interval - 可靠度区间 [下限, 上限]
    
    % 获取表达式中的所有符号变量
    sym_vars = symvar(R_affine);
    
    % 计算常数项（当所有符号变量为零时的值）
    constant_value = double(subs(R_affine, sym_vars, zeros(1, numel(sym_vars))));
    
    % 计算系数之和的绝对值（不确定性的总影响）
    coeff_sum = 0;
    for i = 1:length(sym_vars)
        % 计算当前符号变量的偏导数（线性系数）
        partial = diff(R_affine, sym_vars(i));
        
        % 计算系数值（当所有变量为零时的偏导数值）
        coeff_value = double(subs(partial, sym_vars, zeros(1, numel(sym_vars))));
        
        % 累加绝对值（考虑最坏情况的影响）
        coeff_sum = coeff_sum + abs(coeff_value);
    end
    
    % 计算区间边界
    lower = constant_value - coeff_sum;  % 下限 = 常数项 - 系数绝对值之和
    upper = constant_value + coeff_sum;  % 上限 = 常数项 + 系数绝对值之和
    
    % 返回可靠度区间
    interval = [lower, upper];
end

function product = interval_product(int1, int2)
    % 计算两个区间的乘积区间
    % 输入：
    %   int1 - 第一个区间 [a, b]
    %   int2 - 第二个区间 [c, d]
    % 输出：
    %   product - 乘积区间 [min(ac,ad,bc,bd), max(ac,ad,bc,bd)]
    
    a = int1(1); % 第一个区间的下限
    b = int1(2); % 第一个区间的上限
    c = int2(1); % 第二个区间的下限
    d = int2(2); % 第二个区间的上限
    
    % 计算所有可能的组合
    products = [a*c, a*d, b*c, b*d];
    
    % 确定乘积区间的下限和上限
    lower = min(products);
    upper = max(products);
    
    % 返回乘积区间
    product = [lower, upper];
end