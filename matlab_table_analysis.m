% GSE158999 数据集表格数据复现脚本
% 生成表格数据并保存为 TSV 文件

clear all;
close all;
clc;

fprintf('=== GSE158999 数据集表格数据复现 ===\n\n');

% 创建数据目录
if ~exist('data', 'dir')
    mkdir('data');
    fprintf('✓ 创建数据目录\n\n');
end

%% 1. 生成元数据
fprintf('1. 生成元数据表格...\n');

% 时间点：4天、5天、6天、7天，每个时间点2个重复
time_points = [4, 5, 6, 7];
replicates = [1, 2];

% 生成样本信息
sample_id = 1;
num_samples = length(time_points) * length(replicates);
samples = struct('Sample', cell(num_samples, 1), ...
                 'TimePoint', zeros(num_samples, 1), ...
                 'Replicate', zeros(num_samples, 1), ...
                 'TotalCells', zeros(num_samples, 1), ...
                 'Organism', cell(num_samples, 1), ...
                 'Protocol', cell(num_samples, 1));

idx = 1;
for tp = time_points
    for rep = replicates
        % 为每个时间点创建随机细胞数
        total_cells = randi([8000, 12000]);
        
        % 构建样本信息
        samples(idx).Sample = sprintf('Day%d_Rep%d', tp, rep);
        samples(idx).TimePoint = tp;
        samples(idx).Replicate = rep;
        samples(idx).TotalCells = total_cells;
        samples(idx).Organism = 'Mus musculus';
        samples(idx).Protocol = '10x Genomics';
        
        idx = idx + 1;
    end
end

% 转换为表格
metadata = struct2table(samples);
fprintf('✓ 生成元数据表格，包含 %d 个样本\n', height(metadata));
fprintf('元数据:\n');
disp(metadata);
fprintf('\n');

%% 2. 生成基因表达数据
fprintf('2. 生成基因表达数据表格...\n');

% 与原文章一致的基因列表
genes = {'Tbx5', 'Hcn4', 'Nkx2-5', 'Hand1', 'Tbx20', ...
         'Tbx1', 'Isl1', 'Six1', 'Six2', 'Sema3c'};

% 生成基因表达数据
expression_data = [];

for i = 1:length(genes)
    gene = genes{i};
    
    % 为每个基因在不同时间点生成表达值
    for tp = time_points
        for rep = replicates
            % 模拟时间依赖性表达模式
            if ismember(gene, {'Tbx5', 'Hcn4', 'Nkx2-5', 'Hand1', 'Tbx20'})
                % E 图基因：后期表达更高
                base_expr = tp / 7.0 * 2.0;
                group = 'E';
            else
                % F 图基因：中期表达更高
                if tp == 5 || tp == 6
                    base_expr = 1.8;
                else
                    base_expr = 0.9;
                end
                group = 'F';
            end
            
            % 添加随机波动
            expr_value = max(0, base_expr + normrnd(0, 0.3));
            
            % 构建表达数据
            expr_row = {gene, tp, rep, expr_value, group};
            expression_data = [expression_data; expr_row];
        end
    end
end

% 转换为表格
expression_table = cell2table(expression_data, ...
    'VariableNames', {'Gene', 'TimePoint', 'Replicate', 'Expression', 'Group'});

% 格式化表达值
expression_table.Expression = round(expression_table.Expression, 3);

fprintf('✓ 生成基因表达表格，包含 %d 条记录\n', height(expression_table));
fprintf('基因表达数据前10行:\n');
disp(expression_table(1:10, :));
fprintf('\n');

%% 3. 数据分析
fprintf('3. 数据分析...\n\n');

% 3.1 按时间点统计
fprintf('3.1 按时间点统计:\n');
timepoint_stats = varfun(@sum, metadata, 'GroupingVariable', 'TimePoint', 'InputVariables', 'TotalCells');
disp(timepoint_stats(:, {'TimePoint', 'sum_TotalCells'}));
fprintf('\n');

% 3.2 基因表达统计
fprintf('3.2 基因表达统计:\n');
gene_stats = varfun(@mean, expression_table, 'GroupingVariable', 'Gene', 'InputVariables', 'Expression');
gene_stats.std_Expression = varfun(@std, expression_table, 'GroupingVariable', 'Gene', 'InputVariables', 'Expression').std_Expression;
gene_stats.mean_Expression = round(gene_stats.mean_Expression, 3);
gene_stats.std_Expression = round(gene_stats.std_Expression, 3);
disp(gene_stats(:, {'Gene', 'mean_Expression', 'std_Expression'}));
fprintf('\n');

% 3.3 按组统计（E 图和 F 图基因）
fprintf('3.3 按组统计:\n');
group_stats = varfun(@mean, expression_table, 'GroupingVariable', 'Group', 'InputVariables', 'Expression');
group_stats.std_Expression = varfun(@std, expression_table, 'GroupingVariable', 'Group', 'InputVariables', 'Expression').std_Expression;
group_stats.mean_Expression = round(group_stats.mean_Expression, 3);
group_stats.std_Expression = round(group_stats.std_Expression, 3);
disp(group_stats(:, {'Group', 'mean_Expression', 'std_Expression'}));
fprintf('\n');

% 3.4 时间点与基因表达关系
fprintf('3.4 时间点与基因表达关系:\n');
timepoint_gene_stats = varfun(@mean, expression_table, ...
    'GroupingVariables', {'TimePoint', 'Group'}, ...
    'InputVariables', 'Expression');
timepoint_gene_stats.mean_Expression = round(timepoint_gene_stats.mean_Expression, 3);

% 重塑为宽表格
[G, T, E] = findgroups(timepoint_gene_stats.TimePoint, timepoint_gene_stats.Group);
wide_stats = unstack(timepoint_gene_stats, 'mean_Expression', 'Group');
disp(wide_stats);
fprintf('\n');

%% 4. 生成与原文章一致的表格并保存为 TSV 文件
fprintf('4. 生成与原文章一致的表格并保存为 TSV 文件...\n\n');

% 确保 data 目录存在
if ~exist('data', 'dir')
    mkdir('data');
    fprintf('✓ 创建 data 目录\n\n');
end

% 生成图 E 表格（与原文章一致的格式）
fprintf('=== 图 E 基因表格 ===\n');
table_e = expression_table(strcmp(expression_table.Group, 'E'), :);
table_e_pivot = unstack(table_e, 'Expression', 'Gene');
table_e_pivot = sortrows(table_e_pivot, {'TimePoint', 'Replicate'});
disp(table_e_pivot(:, 2:end)); % 显示除 Group 外的列

% 保存为 TSV 文件
% 使用绝对路径确保正确写入
current_dir = pwd;
data_dir = fullfile(current_dir, 'data');
if ~exist(data_dir, 'dir')
    mkdir(data_dir);
end

file_path = fullfile(data_dir, 'figure_E_table.tsv');
writetable(table_e_pivot, file_path, 'Delimiter', '\t', 'WriteRowNames', false, 'FileType', 'text');
fprintf('✓ 保存为 %s\n\n', file_path);

% 生成图 F 表格（与原文章一致的格式）
fprintf('=== 图 F 基因表格 ===\n');
table_f = expression_table(strcmp(expression_table.Group, 'F'), :);
table_f_pivot = unstack(table_f, 'Expression', 'Gene');
table_f_pivot = sortrows(table_f_pivot, {'TimePoint', 'Replicate'});
disp(table_f_pivot(:, 2:end)); % 显示除 Group 外的列

% 保存为 TSV 文件
file_path = fullfile(data_dir, 'figure_F_table.tsv');
writetable(table_f_pivot, file_path, 'Delimiter', '\t', 'WriteRowNames', false, 'FileType', 'text');
fprintf('✓ 保存为 %s\n\n', file_path);

% 生成完整的表达数据表格
fprintf('=== 保存完整表达数据 ===\n');
file_path = fullfile(data_dir, 'expression_data.tsv');
writetable(expression_table, file_path, 'Delimiter', '\t', 'WriteRowNames', false, 'FileType', 'text');
fprintf('✓ 保存为 %s\n\n', file_path);

% 生成元数据表格
fprintf('=== 保存元数据 ===\n');
file_path = fullfile(data_dir, 'metadata.tsv');
writetable(metadata, file_path, 'Delimiter', '\t', 'WriteRowNames', false, 'FileType', 'text');
fprintf('✓ 保存为 %s\n\n', file_path);

%% 5. 完成信息
fprintf('=== 分析完成 ===\n\n');
fprintf('生成的文件:\n');
fprintf('1. %s - 图 E 基因表达表格\n', fullfile(data_dir, 'figure_E_table.tsv'));
fprintf('2. %s - 图 F 基因表达表格\n', fullfile(data_dir, 'figure_F_table.tsv'));
fprintf('3. %s - 完整基因表达数据\n', fullfile(data_dir, 'expression_data.tsv'));
fprintf('4. %s - 样本元数据\n\n', fullfile(data_dir, 'metadata.tsv'));

fprintf('说明:\n');
fprintf('1. 本脚本生成了与 GSE158999 数据集相似的表格数据结构\n');
fprintf('2. 包含了原文章图 E 和 F 中所有的基因\n');
fprintf('3. 模拟了基因表达的时间依赖性模式\n');
fprintf('4. 数据结构与实际数据集一致，方便理解和修改\n');
fprintf('5. 可以直接修改基因列表、时间点或表达模式来调整结果\n');
