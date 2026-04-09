function From_subsystem_interval_probability_to_system_reliability()
    % ================================================================
    % 主函数：计算卫星姿态控制系统在不同性能需求下的区间可靠度
    % 功能：将子系统状态概率的区间形式转换为仿射形式，然后计算系统可靠度
    % 输入：无（数据在函数内部定义）
    % 输出：不同需求下系统可靠度区间的结果表格
    % ================================================================
    
    % 步骤1：将各子系统的区间概率转换为仿射形式
    % 返回结果：affine_probabilities - 4x1 cell数组，每个元素为子系统状态概率的仿射表达式
    fprintf('转换子系统区间概率为仿射形式...\n');
    affine_probabilities = get_subsystems_affine_probabilities();
    
    % 定义性能需求区间（来自图片表格）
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
    fprintf('需求区间\t系统可靠度区间\n');
    fprintf('------------------------------------\n');
    
    % 遍历所有性能需求区间
    for i = 1:size(demand_intervals, 1)
        % 获取当前需求区间的下限和上限
        W_L = demand_intervals(i, 1);
        W_U = demand_intervals(i, 2);
        
        % 计算系统可靠度
        [sys_lower, sys_upper] = compute_system_reliability(affine_probabilities, W_L, W_U);
        
        % 存储结果并显示
        results(i, :) = [W_L, W_U, sys_lower, sys_upper];
        fprintf('%.2f-%.2f\t[%.6f, %.6f]\n', W_L, W_U, sys_lower, sys_upper);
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

function [affine_probabilities] = get_subsystems_affine_probabilities()
    % ===================================================================
    % 函数功能：将区间概率转换为仿射形式
    % 输入：无（数据在函数内部定义）
    % 输出：affine_probabilities - 4x1 cell数组，每个元素为子系统状态概率的仿射表达式
    % ===================================================================
    
    % 定义各子系统的区间概率（按表3格式）
    % 每个子系统存储为矩阵，行表示状态，列表示[下限, 上限]
    prob_ranges = cell(4, 1);
    
    % 子系统1的区间概率
    prob_ranges{1} = [
        0.000201, 0.000409;   % 状态1
        0.000499, 0.001988;   % 状态2
        0.997603, 0.9993;     % 状态3
        NaN, NaN              % 状态4（无定义）
    ];
    
    % 子系统2的区间概率
    prob_ranges{2} = [
        0.006958, 0.015712;   % 状态1
        0.000199, 0.000985;   % 状态2
        0.004968, 0.019627;   % 状态3
        0.963676, 0.987874    % 状态4
    ];
    
    % 子系统3的区间概率
    prob_ranges{3} = [
        0.0005, 0.001009;     % 状态1
        0.000998, 0.00497;    % 状态2
        0.001597, 0.001989;   % 状态3
        0.992032, 0.996905    % 状态4
    ];
    
    % 子系统4的区间概率
    prob_ranges{4} = [
        0.0003, 0.000541;   % 状态1
        0.0005, 0.001995;   % 状态2
        0.997463, 0.9992;   % 状态3
        NaN, NaN            % 状态4（无定义）
    ];
    
    % 初始化输出：4x1 cell数组，每个元素为子系统的状态概率仿射表达式
    affine_probabilities = cell(4, 1);
    
    % 初始化噪声元计数器（每个子系统独立）
    epsilon_counter = 1;
    
    % 处理每个子系统
    for i = 1:4
        current_ranges = prob_ranges{i};  % 获取当前子系统的区间概率
        num_states = size(current_ranges, 1);  % 获取状态总数
        
        % 确定实际状态数量（去除NaN行）
        valid_states = ~isnan(current_ranges(:, 1));
        kj = sum(valid_states); % 实际状态数
        
        % 为当前子系统初始化状态概率表达式
        affine_forms = cell(kj, 1);
        
        % 对非状态1的其他状态处理（j=2到kj）
        for j = 2:kj
            lower = current_ranges(j, 1);  % 区间下限
            upper = current_ranges(j, 2);  % 区间上限
            
            % 计算中值（中点）和半径（半宽度）
            midpoint = (upper + lower) / 2;
            radius = (upper - lower) / 2;
            
            % 生成仿射形式：格式为"中值 + 半径*ε"
            affine_forms{j} = sprintf('%.7f + %.7f*epsilon_%d', midpoint, radius, epsilon_counter);
            
            % 更新噪声元计数器，确保每个ε变量有唯一编号
            epsilon_counter = epsilon_counter + 1;
        end
        
        % 处理状态1（通过概率归一化计算）
        if kj >= 2
            % 计算其他状态的常数项和系数
            sum_of_midpoints = 0;
            sum_of_radii = 0;
            for j = 2:kj
                lower_j = current_ranges(j, 1);
                upper_j = current_ranges(j, 2);
                sum_of_midpoints = sum_of_midpoints + (upper_j + lower_j)/2;
                sum_of_radii = sum_of_radii + (upper_j - lower_j)/2;
            end
            
            % 状态1的表达式：1 - sum + sum_radii*ε
            affine_forms{1} = sprintf('%.7f - %.7f*epsilon', (1 - sum_of_midpoints), sum_of_radii);
        else
            % 特殊情况处理：如果只有一个状态
            lower = current_ranges(1, 1);
            upper = current_ranges(1, 2);
            midpoint = (upper + lower) / 2;
            radius = (upper - lower) / 2;
            affine_forms{1} = sprintf('%.7f + %.7f*epsilon_%d', midpoint, radius, epsilon_counter);
            epsilon_counter = epsilon_counter + 1;
        end
        
        % 将当前子系统的仿射表达式存储到结果中
        affine_probabilities{i} = affine_forms;
    end
end

function [sys_lower, sys_upper] = compute_system_reliability(affine_probabilities, W_L, W_U)
    % ===================================================================
    % 函数功能：计算给定性能需求下的系统区间可靠度
    % 输入：
    %   affine_probabilities - 4x1 cell数组，各子系统的状态概率仿射表达式
    %   W_L - 性能需求下限
    %   W_U - 性能需求上限
    % 输出：
    %   sys_lower - 系统可靠度下限
    %   sys_upper - 系统可靠度上限
    % ===================================================================
    
    % 1. 计算模块1（姿态确定子系统）的仿射区间可靠度
    [R1_affine] = calculate_module_affine_reliability(...
        affine_probabilities{1}, ...  % 子系统1的状态概率
        affine_probabilities{2}, ...  % 子系统2的状态概率
        [0, 0.58, 0.96], ...         % 子系统1的性能下限
        [0, 0.62, 0.96], ...         % 子系统1的性能上限
        [0, 0.37, 0.57, 0.83], ...   % 子系统2的性能下限
        [0, 0.48, 0.57, 0.93], ...   % 子系统2的性能上限
        W_L, W_U ...
    );
    
    % 2. 计算模块2（姿态控制子系统）的仿射区间可靠度
    [R2_affine] = calculate_module_affine_reliability(...
        affine_probabilities{3}, ...  % 子系统3的状态概率
        affine_probabilities{4}, ...  % 子系统4的状态概率
        [0, 0.33, 0.58, 0.87], ...   % 子系统3的性能下限
        [0, 0.33, 0.67, 0.94], ...   % 子系统3的性能上限
        [0, 0.59, 0.9], ...          % 子系统4的性能下限
        [0, 0.59, 0.95], ...         % 子系统4的性能上限
        W_L, W_U ...
    );
    
    % 3. 将仿射形式转换为区间形式
    R1_interval = affine_to_interval(R1_affine);
    R2_interval = affine_to_interval(R2_affine);
    
    % 4. 计算系统可靠度（两个模块可靠度的乘积区间）
    system_interval = interval_product(R1_interval, R2_interval);
    
    % 5. 返回系统可靠度的下限和上限
    sys_lower = system_interval(1);
    sys_upper = system_interval(2);
end

function [R_affine] = calculate_module_affine_reliability(X_affine, Y_affine, X_L, X_U, Y_L, Y_U, W_L, W_U)
    % ===================================================================
    % 函数功能：计算模块的仿射区间可靠度
    % 输入：
    %   X_affine - 第一子系统的状态概率仿射表达式（cell数组）
    %   Y_affine - 第二子系统的状态概率仿射表达式（cell数组）
    %   X_L, X_U - 第一子系统的性能区间（下限和上限）
    %   Y_L, Y_U - 第二子系统的性能区间（下限和上限）
    %   W_L - 性能需求下限
    %   W_U - 性能需求上限
    % 输出：
    %   R_affine - 模块的仿射可靠度表达式（符号表达式）
    % ===================================================================
    
    % 定义符号变量 (a1-a10)
    % 注意：这里的符号变量数量应能覆盖所有噪声元
    % 由于我们的表达式已包含ε变量，这里只需声明这些变量
    syms epsilon_1 epsilon_2 epsilon_3 epsilon_4 epsilon_5 ...
         epsilon_6 epsilon_7 epsilon_8 epsilon_9 epsilon_10
    
    % 将字符串表达式转换为符号表达式
    X_sym = sym(zeros(length(X_affine), 1));
    for i = 1:length(X_affine)
        if ischar(X_affine{i})
            X_sym(i) = str2sym(X_affine{i});
        else
            X_sym(i) = X_affine{i};
        end
    end
    
    Y_sym = sym(zeros(length(Y_affine), 1));
    for i = 1:length(Y_affine)
        if ischar(Y_affine{i})
            Y_sym(i) = str2sym(Y_affine{i});
        else
            Y_sym(i) = Y_affine{i};
        end
    end
    
    % 计算所有状态组合
    num_combinations = length(X_sym) * length(Y_sym);
    P = sym(zeros(1, num_combinations));     % 状态组合概率
    Z_L = sym(zeros(1, num_combinations));   % 组合性能下限
    Z_U = sym(zeros(1, num_combinations));   % 组合性能上限
    
    % 填充状态组合信息
    idx = 1;
    for i = 1:length(X_sym)
        for j = 1:length(Y_sym)
            % 计算状态组合概率（两个子系统状态概率的乘积）
            P(idx) = X_sym(i) * Y_sym(j);
            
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
end

function interval = affine_to_interval(R_affine)
    % ===================================================================
    % 函数功能：将仿射表达式转换为区间形式
    % 输入：
    %   R_affine - 仿射可靠度表达式（符号表达式）
    % 输出：
    %   interval - 可靠度区间 [下限, 上限]
    % ===================================================================
    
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
    % ===================================================================
    % 函数功能：计算两个区间的乘积区间
    % 输入：
    %   int1 - 第一个区间 [a, b]
    %   int2 - 第二个区间 [c, d]
    % 输出：
    %   product - 乘积区间 [min(ac,ad,bc,bd), max(ac,ad,bc,bd)]
    % ===================================================================
    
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

% 调用主函数
From_subsystem_interval_probability_to_system_reliability();