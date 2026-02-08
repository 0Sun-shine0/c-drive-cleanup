import os
import pandas as pd
import numpy as np
import urllib.request
import gzip

# 设置工作目录
os.chdir("D:/Code/Web")

# 创建必要的目录
if not os.path.exists("data"):
    os.makedirs("data")

print("开始分析 GSE158999 数据集...")

# 下载必要的文件
def download_file(url, filename):
    try:
        print(f"下载 {filename}...")
        urllib.request.urlretrieve(url, filename)
        print(f"✓ 下载成功")
        return True
    except Exception as e:
        print(f"✗ 下载失败: {e}")
        return False

# 下载数据集文件
download_file("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE158nnn/GSE158999/suppl/GSE158999_barcodes.tsv.gz", "data/barcodes.tsv.gz")
download_file("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE158nnn/GSE158999/suppl/GSE158999_features.tsv.gz", "data/features.tsv.gz")
download_file("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE158nnn/GSE158999/suppl/GSE158999_matrix.mtx.gz", "data/matrix.mtx.gz")
download_file("https://ftp.ncbi.nlm.nih.gov/geo/series/GSE158nnn/GSE158999/suppl/GSE158999_metadata.tsv.gz", "data/metadata.tsv.gz")

# 读取数据
def read_gzipped_tsv(filename):
    with gzip.open(filename, 'rt') as f:
        return pd.read_csv(f, sep='\t')

print("读取数据...")

# 读取元数据
metadata = read_gzipped_tsv("data/metadata.tsv.gz")
print(f"元数据形状: {metadata.shape}")
print("元数据列:", metadata.columns.tolist())

# 读取特征文件（基因信息）
features = read_gzipped_tsv("data/features.tsv.gz")
print(f"基因信息形状: {features.shape}")
print("基因信息列:", features.columns.tolist())

# 读取 barcode 文件
with gzip.open("data/barcodes.tsv.gz", 'rt') as f:
    barcodes = [line.strip() for line in f]
print(f"细胞数量: {len(barcodes)}")

# 打印前几行数据用于验证
print("\n=== 元数据前5行 ===")
print(metadata.head())

print("\n=== 基因信息前5行 ===")
print(features.head())

print("\n=== 前5个细胞 barcode ===")
print(barcodes[:5])

# 分析数据
def analyze_data(metadata):
    print("\n=== 数据统计分析 ===")
    
    # 按时间点统计
    if 'time_point' in metadata.columns:
        print("\n按时间点统计:")
        print(metadata['time_point'].value_counts())
    elif 'days' in metadata.columns:
        print("\n按天数统计:")
        print(metadata['days'].value_counts())
    
    # 检查重复样本
    print("\n重复样本检查:")
    duplicates = metadata.duplicated()
    print(f"重复样本数: {duplicates.sum()}")
    
    return metadata.describe()

# 执行分析
descriptive_stats = analyze_data(metadata)
print("\n=== 描述性统计 ===")
print(descriptive_stats)

# 保存结果
print("\n保存分析结果...")
metadata.to_csv("data/processed_metadata.csv", index=False)
print("✓ 保存成功: data/processed_metadata.csv")

print("\n分析完成！")
print("生成的文件:")
print("- data/processed_metadata.csv (处理后的元数据)")
print("\n提示: 可以通过修改本脚本中的分析部分来适应不同的分析需求。")
