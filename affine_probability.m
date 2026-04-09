function affine_probability()
    % =============================================
    % 函数功能：将区间概率转换为仿射形式
    % 输入：无（数据在函数内部定义）
    % 输出：打印各子系统状态的仿射概率表达式
    % =============================================
    
    % 定义各子系统的区间概率（按表3格式）
    % 每个子系统存储为矩阵，行表示状态，列表示[下限, 上限]
    % 使用cell数组存储，因为不同子系统的状态数可能不同
    prob_ranges = cell(4, 1);
    
    % -----------------------------------------------------------------
    % 子系统1 (i=1) 的区间概率
    % 格式说明：
    % 每行对应一个状态，列1为下限，列2为上限
    % NaN表示该状态不存在（如子系统1没有状态4）
    % -----------------------------------------------------------------
    prob_ranges{1} = [
        0.000201, 0.000409;   % 子系统1处于状态1的概率（将被归一化）
        0.000499, 0.001988;   % 状态2
        0.997603, 0.9993;     % 状态3
        NaN, NaN              % 状态4（无定义）
    ];
    
    % 子系统2 (i=2) 的区间概率
    prob_ranges{2} = [
        0.006958, 0.015712;   % 子系统2处于状态1的概率（将被归一化）
        0.000199, 0.000985;   % 状态2
        0.004968, 0.019627;   % 状态3
        0.963676, 0.987874    % 状态4
    ];
    
    % 子系统3 (i=3) 的区间概率
    prob_ranges{3} = [
        0.0005, 0.001009;     % 子系统3处于状态1的概率（将被归一化）
        0.000998, 0.00497;    % 状态2
        0.001597, 0.001989;   % 状态3
        0.992032, 0.996905    % 状态4
    ];
    
    % 子系统4 (i=4) 的区间概率
    prob_ranges{4} = [
        0.0003, 0.000541;   % 子系统4处于状态1的概率（将被归一化）
        0.0005, 0.001995;   % 状态2
        0.997463, 0.9992;   % 状态3
        NaN, NaN              % 状态4（无定义）
    ];
    
    % 初始化噪声元计数器（每个子系统独立）
    % 用于生成唯一的ε编号（ε_1, ε_2,...）
    epsilon_counter = 1;
    
    % =============================================
    % 主循环：处理每个子系统
    % =============================================
    for i = 1:4
        fprintf('===== 子系统 %d =====\n', i);
        current_ranges = prob_ranges{i};  % 获取当前子系统的区间概率
        num_states = size(current_ranges, 1);  % 获取状态总数（包括NaN）
        
        % 确定实际状态数量（去除NaN行）
        % valid_states是逻辑数组，标记哪些状态是有效的
        valid_states = ~isnan(current_ranges(:, 1));
        kj = sum(valid_states); % 实际状态数（kj）
        
        % =========================================
        % 步骤1：处理非状态1的其他状态（j=2到kj）
        % =========================================
        
        % 初始化存储：
        % affine_forms - 存储仿射形式的字符串
        % epsilons_used - 存储使用的ε变量名
        % midpoints - 存储区间中值（用于归一化计算）
        % radii - 存储区间半径（用于归一化计算）
        affine_forms = cell(kj-1, 1);
        epsilons_used = cell(kj-1, 1);
        midpoints = zeros(kj-1, 1);
        radii = zeros(kj-1, 1);
        
        % 遍历从状态2到最后一个状态
        for j = 2:kj
            lower = current_ranges(j, 1);  % 区间下限
            upper = current_ranges(j, 2);  % 区间上限
            
            % 计算中值（中点）和半径（半宽度）
            midpoint = (upper + lower) / 2;
            radius = (upper - lower) / 2;
            
            % 生成仿射形式字符串，格式为"中值 + 半径*ε"
            eps_name = sprintf('ε_%d', epsilon_counter);
            affine_form = sprintf('%.7f + %.7f%s', midpoint, radius, eps_name);
            
            % 存储结果（索引为j-1，因为从状态2开始）
            affine_forms{j-1} = affine_form;
            epsilons_used{j-1} = eps_name;
            midpoints(j-1) = midpoint;
            radii(j-1) = radius;
            
            % 打印当前状态的仿射形式
            fprintf('<p_{%d%d}^⊕(t)> = %s\n', i, j, affine_form);
            
            % 更新噪声元计数器，确保每个ε变量有唯一编号
            epsilon_counter = epsilon_counter + 1;
        end
        
        % =========================================
        % 步骤2：处理状态1（通过概率归一化计算）
        % 公式：p1 = 1 - sum(pj), j=2..kj
        % =========================================
        if kj >= 2
            % 计算常数项：1减去所有其他状态的中值之和
            const_term = 1 - sum(midpoints);
            
            % 构建噪声元项字符串
            % 每个噪声元项的形式为" - 半径*ε"
            eps_terms = '';
            for j = 1:kj-1
                eps_terms = [eps_terms sprintf(' - %.7f%s', radii(j), epsilons_used{j})];
            end
            
            % 生成最终表达式：常数项 + 噪声元项
            final_affine = sprintf('%.7f%s', const_term, eps_terms);
            
            % 打印状态1的仿射形式
            fprintf('<p_{%d1}^⊕(t)> = %s\n', i, final_affine);
        else
            % 特殊情况处理：如果只有一个状态（理论上不应该发生）
            lower = current_ranges(1, 1);
            upper = current_ranges(1, 2);
            midpoint = (upper + lower) / 2;
            radius = (upper - lower) / 2;
            fprintf('<p_{%d1}^⊕(t)> = %.7f + %.7fε_%d\n', i, midpoint, radius, epsilon_counter);
            epsilon_counter = epsilon_counter + 1;
        end
        
        % 打印空行分隔不同子系统的结果
        fprintf('\n');
    end
end