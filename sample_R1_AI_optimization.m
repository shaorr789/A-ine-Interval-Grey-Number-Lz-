%% 用于求解分系统的区间可靠度的仿射形式
% （《基于多态系统理论的可靠性分析与优化设计方法研究》）
% 通用代码-可用于求解系统串并联

function [result_decimal] = sample_R1_AI_optimization()
    % 定义符号变量
    syms a1 a2 a3 a4         % ai代表噪声元
    
    % 定义部件状态概率
    X = [0.1-0.005*a1-0.005*a2, 0.1+0.005*a2, 0.8+0.005*a1];  % 部件1状态概率
    Y = [0.1-0.005*a3-0.005*a4, 0.2 + 0.005*a4, 0.7+ 0.005*a3]; % 部件2状态概率
    
    % 定义性能水平范围
    X_L = [0, 0.9, 1.5];   % 部件1性能下限
    X_U = [0, 1.1, 1.5];   % 部件1性能上限
    Y_L = [0, 1.4, 2];     % 部件2性能下限
    Y_U = [0, 1.7, 2];     % 部件2性能上限
    
    % 系统要求范围
    W_L = 1.3;
    W_U = 1.5;
    
    % 初始化变量
    n = length(X)*length(Y);
    P = sym('P', [1, n]);
    Z_L = zeros(1, n);
    Z_U = zeros(1, n);
    
    % 计算联合概率和性能范围
    idx = 1;
    for i = 1:length(X)
        for j = 1:length(Y)
            P(idx) = X(i)*Y(j);
            Z_L(idx) = X_L(i)+Y_L(j);
            Z_U(idx) = X_U(i)+Y_U(j);
            idx = idx + 1;
        end
    end
    
    % 计算可靠度
    R = 0;
    for s = 1:length(P)
        tmp1 = P(s)*max(Z_U(s)-W_L, 0);
        tmp2 = max(Z_U(s)-Z_L(s)+W_U-W_L, Z_U(s)-W_L);
        R = R + tmp1/tmp2;
    end
    
    % 结果处理和显示
    result = expand(R);
    result_decimal = vpa(result, 6);  % 使用6位有效数字显示结果
    disp(result_decimal);
end